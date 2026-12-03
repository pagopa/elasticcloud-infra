variable "prefix" {
  type = string
  validation {
    condition = (
      length(var.prefix) <= 6
    )
    error_message = "Max length is 6 chars."
  }
}

variable "env" {
  type        = string
  description = "(Required) Environment name"

  validation {
    condition     = contains(["dev", "uat", "prod"], var.env)
    error_message = "Env allowed values are: dev, uat, prod"
  }
}

variable "env_short" {
  type = string
  validation {
    condition = (
      length(var.env_short) == 1
    )
    error_message = "Length must be 1 chars."
  }

  validation {
    condition     = contains(["d", "u", "p"], var.env_short)
    error_message = "Env allowed values are: d, u, p"
  }
}


variable "deployment_name" {
  type        = string
  description = "(Required) EC deployment name"
}

variable "lifecycle_policy_wait_for_snapshot" {
  type        = bool
  description = "(Optional) True if the index lifecycle policy has to wait for snapshots before deletion"
  default     = true
}

variable "ilm" {
  type        = map(string)
  description = "(Required) Map containing all the application name for this environment associated to the related index lifecycle management policy to be used for that application. The allowed values are the file names in `default_library/ilm` folder"

  validation {
    condition     = alltrue([for v in values(var.ilm) : !strcontains(v, ".json")])
    error_message = "One or more ilm contains file extension. Use the file name only"
  }

  validation {
    condition     = alltrue([for v in values(var.ilm) : fileexists("${path.module}/default_library/ilm/${v}.json")])
    error_message = "One or more ilm defined does not have the corresponding file configured in the library"
  }
}

variable "ilm_delete_wait_for_snapshot" {
  type        = bool
  description = "Wheather or not the delete phase of every lifecycle policy for this environment needs to wait for snapshot policy to run or not"
}

variable "apm_logs_metrics_ilm" {
  type        = map(string)
  description = "(Required) Map containing the service name which require a custom ilm for this environment associated to the related index lifecycle management policy to be used for that service. The allowed values are the file names in `default_library/ilm` folder"
  default     = {}
  validation {
    condition     = alltrue([for v in values(var.apm_logs_metrics_ilm) : !strcontains(v, ".json")])
    error_message = "One or more ilm contains file extension. Use the file name only"
  }

  validation {
    condition     = alltrue([for v in values(var.apm_logs_metrics_ilm) : fileexists("${path.module}/default_library/ilm/${v}.json")])
    error_message = "One or more ilm defined does not have the corresponding file configured in the library"
  }
}

variable "primary_shard_count" {
  type        = number
  description = "(Optional) Number of primary shards to be used for the index template. Default is 1. keep in mind to tune this value accordingly to the available number of nodes"
  default     = 1
}

variable "total_shards_per_node" {
  type        = number
  description = "(Optional) Maximum number of shards (primary + replica) to be stored on a node for each index. Default is 2."
  default     = 2
}


variable "app_connectors" {
  type = map(object({
    type           = string
    secret_key     = string
    secret_headers = optional(map(string), {}) #key is the header name, value is the key vault secret name containing the header value
  }))

  description = "(optional) Map of <connector name>-<connector details> for additional connectors dedicated to app alerts. supports slack and jsm and cloudo type"

  default = {}

  validation {
    condition = (
      alltrue([for i in var.app_connectors : contains(["slack", "jira-service-management", "webhook"], i.type)])
    )
    error_message = "Only 'slack', 'jira-service-management' and 'webhook' types are supported"
  }
}

variable "system_connectors" {
  type = map(object({
    type           = string
    secret_key     = string
    secret_headers = optional(map(string), {}) #key is the header name, value is the key vault secret name containing the header value
  }))

  description = "(optional) Map of <connector name>-<connector details> for additional connectors dedicated to system alerts. supports slack and jsm and cloudo type"

  default = {}

  validation {
    condition = (
      alltrue([for i in var.system_connectors : contains(["slack", "jira-service-management", "webhook"], i.type)])
    )
    error_message = "Only 'slack', 'jira-service-management' and 'webhook' types are supported"
  }
}

variable "email_recipients" {
  type        = map(list(string))
  description = "(Optional) Map of List of email recipients associated to a name. to be used for email alerts. Default is empty"
  default     = {}
}

variable "alert_channels" {
  type = object({
    email  = bool
    slack  = bool
    jsm    = bool
    cloudo = bool
  })

  description = "(Optional) Map of alert channels to be used for alerts. Default is all false"
  default = {
    email  = false
    slack  = false
    jsm    = false
    cloudo = false
  }
}

variable "infra_alert_channels" {
  description = "Channels used to notify alerts to infra team"
  type = object({
    jsm    = bool
    email  = bool
    slack  = bool
    cloudo = bool
  })
  default = {
    slack  = true
    email  = false
    jsm    = false
    cloudo = false
  }
}


variable "system_overlog_alert_configuration" {
  description = "Configuration for system overlog alerting"
  type = object({
    lookback_comparison_hours      = number
    threshold                      = number
    window_size_hours              = number
    trigger_after_consecutive_runs = optional(number, 3)
  })
  default = {
    lookback_comparison_hours      = 24
    threshold                      = 20
    window_size_hours              = 1
    trigger_after_consecutive_runs = 3
  }
}

variable "refresh_interval" {
  type        = string
  description = "Refresh interval for the index template"
  default     = "5s"
}

variable "log_filtering_defaults" {
  type = object({
    sampling = object({
      enabled    = bool
      percentage = number
      keep = object({
        field           = string
        values          = list(string)
        field_structure = string
      })
    })
    field_filtering = object({
      enabled         = bool
      filters        = optional(list(object({
        field           = string
        field_structure = string
        values          = list(string)
      })), [])
    })
  })
  description = "(Optional) Default log filtering configuration to be used for all applications. If not provided, the default will be used"
  default = {
    sampling = {
      enabled    = true
      percentage = 50
      keep = {
        field           = "log.level"
        values          = ["ERROR", "WARN"]
        field_structure = "flat"
      }
    }
    field_filtering = {
      enabled         = true
      filters = [
        {
          field           = "log.level"
          field_structure = "flat"
          values          = ["DEBUG", "TRACE"]
        }
      ]
    }
  }
}
