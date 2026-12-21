prefix    = "pagopa"
env_short = "p"
env       = "prod"

deployment_name = "pagopa-p-weu-ec"


aks_config = [
  {
    name = "pagopa-p-weu-prod-aks"
    elastic_agent = {
      namespace        = "elastic-cloud-agent"
      create_ns        = true
      tolerated_taints = [{ key = "dedicated" }]
    }
    otel = {
      namespace = "elastic-system"
      create_ns = false
    }
  },
  {
    name = "pagopa-p-itn-prod-aks"
    elastic_agent = {
      namespace        = "elastic-cloud-agent"
      create_ns        = true
      tolerated_taints = [{ key = "dedicated" }, { key = "paymentWalletOnly" }]
    }
    otel = {
      namespace = "otel"
      create_ns = true
    }
  }
]

k8s_application_log_instance_names = {
  afm = [
    "pagopaafmcalculator-microservice-chart",
    "pagopaafmmarketplacebe-microservice-chart",
    "pagopaafmutils-microservice-chart"
  ]
  apiconfig = [
    "pagopaapiconfig-postgresql",
    "pagopaapiconfig-oracle",
    "apiconfig-selfcare-integration-postgresql",
    "cache-oracle",
    "cache-postgresql",
    "cache-replica-oracle",
    "cache-replica-postgresql"
  ]
  backoffice = [
    "pagopaselfcaremsbackofficebackend-microservice-chart",
    "backoffice-external"
  ]
  bizevents = [
    "pagopabizeventsdatastore-pagopa-biz-events-datastore",
    "pagopabizeventsdatastore-pagopa-biz-events-view",
    "pagopabizeventsservice-microservice-chart",
    "pagopanegativebizeventsdatastore-microservice-chart"
  ]
  checkout = [
    "pagopa-checkout-auth-service"
  ]
  ecommerce = [
    "pagopaecommerceeventdispatcherservice-microservice-chart",
    "pagopaecommercepaymentmethodsservice-microservice-chart",
    "pagopaecommercepaymentrequestsservice-microservice-chart",
    "pagopaecommercetransactionsservice-microservice-chart",
    "pagopaecommercetxschedulerservice-microservice-chart",
    "pagopanotificationsservice-microservice-chart",
    "pagopa-jwt-issuer-service",
    "pagopa-ecommerce-payment-methods-handler",
    "pagopa-ecommerce-cdc-service"
  ]
  fdr = [
    "fdr-nodo-fdrnodo",
    "pagopafdr-microservice-chart",
    "fdr-technicalsupport-microservice-chart",
    "pagopafdr-scheduler",
    "pagopafdrtoeventhub-fdr1-blobtrigger",
    "pagopafdrtoeventhub-fdr3-blobtrigger",
    "pagopafdrtoeventhub-recovery",
    "pagopa-fdr-2-event-hub",
    "pagopa-fdr-json-to-xml-functions",
    "pagopafdrxmltojson-blobtrigger",
    "pagopafdrxmltojson-httptrigger",
    "pagopafdrxmltojson-queuetrigger"
  ]
  gps = [
    "gpd-core-microservice-chart",
    "pagopagpdpayments-microservice-chart",
    "pagopagpdpayments-receipts-backfill-cron",
    "pagopareportingorgsenrollment-microservice-chart",
    "pagopaspontaneouspayments-microservice-chart",
    "gpd-payments-pull",
    "gpd-upload-microservice-chart",
    "gpd-upload-function-microservice-chart",
    "pagopa-gpd-ingestion-manager"
    # "pagopa-gpd-rtp"
  ]
  nodo    = ["nodopagamenti"]
  ndpcron = ["nodocron"]
  pagopawispconverter = [
    "wispsoapconverter",
    "pagopawispconverter-microservice-chart",
    "pagopawispconverterts-microservice-chart"
  ]
  payopt = ["payment-options"]
  printit = [
    "print-payment-notice-service",
    "print-payment-notice-generator",
    "print-payment-notice-functions"
  ]
  receipts = [
    "pagopa-receipt-pdf-generator",
    "pagopa-receipt-pdf-generator-cart",
    "pagopa-receipt-pdf-generator-helpdesk",

    "pagopa-receipt-pdf-helpdesk",

    "pagopa-receipt-pdf-service",
    "pagopa-receipt-pdf-service-helpdesk",

    "pagopa-receipt-pdf-datastore",
    "pagopa-receipt-pdf-datastore-helpdesk",

    "pagopa-receipt-pdf-notifier",
  ]
  crusc8 = [ # AKS deployment names
    "pagopacruscottobackend-microservice-chart",
    "pagopacruscottoingestor-microservice-chart",
    "pagopacruscottosertbackend-microservice-chart"
  ]
  # anonymizer = ["pagopa-anonymizer"]
  ebollo = [
    "pagopa-mbd-service",
    "pagopa-gps-mbd-service"
  ]
  posgw = [
    "pagopa-posgw-debtposition-handler",
    "pagopa-posgw-transactions-handler"
  ]
}

tail_sampling_configuration = {
  enabled                    = true
  probes_sampling_percentage = 10
  sampling_percentage        = 60
  probe_paths                = ["/actuator/health/liveness", "/actuator/health/readiness", "/actuator/health/{*path}", "/health/liveness", "/health/readiness"]
}

otel_exporter_config = {
  queue_size     = 80000
  consumers      = 100
  batch_timeout  = "1s"
  batch_size     = 8192
  batch_max_size = 16384
}

otel_collector_memory_limiter = {
  memory_limit_mib = 4096
  spike_limit_mib  = 1024
  check_interval   = "1s"
}

otel_collector_resources = {
  limits = {
    cpu = "2000m"
  }
  requests = {
    cpu = "1000m"
  }
}

elastic_agent_configuration = {
  version                        = "9.3.2"
  output_worker                  = 2
  output_idle_connection_timeout = "30s"
}

elastic_agent_metric_collection = {
  k8s           = false
  system        = false
  elastic_agent = false
}

otel_lb_install_operator = false

# WEU cluster
otel_lb_cl1_load_balancer = {
  replicas = 3
  resources = {
    requests = { cpu = "100m", memory = "256Mi" }
    limits   = { cpu = "200m", memory = "512Mi" }
  }
}

otel_lb_cl1_sampling = {
  replicas = 3
  resources = {
    requests = { cpu = "100m", memory = "1536Mi" }
    limits   = { cpu = "200m", memory = "2816Mi" }
  }
}
# ITN cluster
otel_lb_cl2_load_balancer = {
  replicas = 3
  resources = {
    requests = { cpu = "100m", memory = "384Mi" }
    limits   = { cpu = "200m", memory = "384Mi" }
  }
}

otel_lb_cl2_sampling = {
  replicas = 3
  resources = {
    requests = { cpu = "100m", memory = "384Mi" }
    limits   = { cpu = "200m", memory = "384Mi" }
  }
}
