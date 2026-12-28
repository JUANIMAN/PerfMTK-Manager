#include <jni.h>
#include <stdint.h>

#define SHM_MAGIC       0x504D544Bu
#define SHM_VERSION     1u
#define SHM_STRUCT_SIZE 2784u
#define SHM_SEQ_OFFSET  8u
#define SHM_WORDS_U32   (SHM_STRUCT_SIZE / 4u)
#define SHM_MAX_RETRIES 3

/*
 * Copies a consistent 2784-byte PerfMTKSharedTelemetry snapshot out of a
 * read-only mmap region using ARM64/ARMv7-safe seqlock atomics.
 * Returns NULL when inactive, writer-busy/torn, or header mismatch.
 */
JNIEXPORT jbyteArray JNICALL
Java_com_perfmtk_manager_ipc_ShmSeqlockReader_nativeReadSnapshot(
        JNIEnv *env,
        jclass clazz,
        jlong mapped_addr) {
    (void)clazz;
    if (mapped_addr == 0) {
        return NULL;
    }

    const uint8_t *base = (const uint8_t *)(uintptr_t)mapped_addr;
    const uint32_t *words = (const uint32_t *)base;
    const uint32_t *seq_ptr = (const uint32_t *)(base + SHM_SEQ_OFFSET);

    uint32_t local_words[SHM_WORDS_U32];

    for (int attempt = 0; attempt < SHM_MAX_RETRIES; ++attempt) {
        uint32_t seq1 = __atomic_load_n(seq_ptr, __ATOMIC_ACQUIRE);
        if (seq1 == 0u || (seq1 & 1u) != 0u) {
            continue;
        }

        /* Relaxed word-wise atomic loads avoid UB / torn reads on ARM64/ARMv7. */
        for (uint32_t i = 0; i < SHM_WORDS_U32; ++i) {
            local_words[i] = __atomic_load_n(&words[i], __ATOMIC_RELAXED);
        }

        __atomic_thread_fence(__ATOMIC_ACQUIRE);
        uint32_t seq2 = __atomic_load_n(seq_ptr, __ATOMIC_RELAXED);

        if (seq1 == seq2) {
            if (local_words[0] != SHM_MAGIC || local_words[1] != SHM_VERSION) {
                return NULL;
            }
            jbyteArray result = (*env)->NewByteArray(env, (jsize)SHM_STRUCT_SIZE);
            if (result == NULL) {
                return NULL;
            }
            (*env)->SetByteArrayRegion(
                env,
                result,
                0,
                (jsize)SHM_STRUCT_SIZE,
                (const jbyte *)local_words
            );
            return result;
        }
    }

    return NULL;
}
