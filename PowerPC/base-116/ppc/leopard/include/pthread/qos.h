#ifndef FLYWEB_QOS_H_
#define FLYWEB_QOS_H_
// En 10.5 no hay clases de servicio: se aceptan y no hacen nada.
typedef enum {
  QOS_CLASS_UNSPECIFIED = 0, QOS_CLASS_BACKGROUND = 9, QOS_CLASS_UTILITY = 17, QOS_CLASS_DEFAULT = 21,
  QOS_CLASS_USER_INITIATED = 25, QOS_CLASS_USER_INTERACTIVE = 33
} qos_class_t;
static inline int pthread_set_qos_class_self_np(qos_class_t c, int p) { (void)c; (void)p; return 0; }
static inline qos_class_t qos_class_self(void) { return QOS_CLASS_UNSPECIFIED; }
#endif
