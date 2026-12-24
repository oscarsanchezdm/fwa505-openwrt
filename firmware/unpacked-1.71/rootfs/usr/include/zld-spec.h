/*****************************************************************************/
/* COMPILE FLAG                                                              */
/*****************************************************************************/
#undef ZLDCONFIG_NEBULA_AP_SUPPORT
#undef ZLDCONFIG_LLDP

/*****************************************************************************/
/* PARAMETER DEFINE                                                          */
/*****************************************************************************/
#define ZLDSYSPARM_NEBULA_NC_RUNNING_CFG_DIR "/var/netopeer/netopeer"
#define ZLDSYSPARM_NEBULA_NC_RUNNING_CFG_BACKUP_DIR "/data/netopeer/config"
#define ZLDSYSPARM_CERT_DEV "/var/netopeer/nebula.cert"
#define NEBULA_AP_RESET_STATUS_FLAG "/data/netopeer/nebula-reset-status"
#define NEBULA_HELP_DNS_FLAG "/data/netopeer/help_dns"
#define ZLDSYSPARM_MODEL_NAME "FWA505"
#define ZLDSYSPARM_CPU_CORE_NUM 4
#define ZLDSYSPARM_ETHWAN_INTERFACE "eth0.2"
#define ZLDSYSPARM_CONFIG_FILE "/xdata/zcfg_config.json"
#define ZLDSYSPARM_WLAN_INDEX 0
#define ZLDSYSPARM_WLAN_CONTENT 0
#define ZLDSYSPARM_WLAN_FILE "/tmp/.mtksoc_assoc_list"
#define ZLDSYSPARM_WLAN_24G 1
#define ZLDSYSPARM_WLAN_24G_NUM 4
#define ZLDSYSPARM_WLAN_5G 1
#define ZLDSYSPARM_WLAN_5G_NUM 4
#undef ZLDSYSPARM_OPAL_VERSION_1
#define ZLDSYSPARM_BUILDIN_CACERT_PATH "/etc/netopeer/cert/cacert.buildin.pem"
#define ZLDSYSPARM_CACERT_PATH "/data/netopeer/cacert.pem"
#undef ZLDSYSPARM_OUTDOOR
#define ZLDSYSPARM_IPV6_464XLAT_CONFIGURABLE 1
