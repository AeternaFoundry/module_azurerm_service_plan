variable "service_plans" {
  description = <<EOT
Map of service_plans, attributes below
Required:
    - location
    - name
    - os_type
    - resource_group_name
    - sku_name
Optional:
    - app_service_environment_id
    - maximum_elastic_worker_count
    - per_site_scaling_enabled
    - premium_plan_auto_scale_enabled
    - tags
    - worker_count
    - zone_balancing_enabled
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                        = string
    name                            = string
    os_type                         = string
    resource_group_name             = string
    sku_name                        = string
    app_service_environment_id      = optional(string)
    maximum_elastic_worker_count    = optional(number)
    per_site_scaling_enabled        = optional(bool)
    premium_plan_auto_scale_enabled = optional(bool)
    tags                            = optional(map(string))
    worker_count                    = optional(number)
    zone_balancing_enabled          = optional(bool)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.service_plans : (
        can(regex("^[0-9a-zA-Z-_]{1,60}$", v.name))
      )
    ])
    error_message = "[from validate.ServicePlanName: must match ^[0-9a-zA-Z-_]{1,60}$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_plans : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_plans : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_plans : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_plans : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_plans : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_plans : (
        contains(["Linux", "Windows", "WindowsContainer"], v.os_type)
      )
    ])
    error_message = "must be one of: \"Linux\", \"Windows\", \"WindowsContainer\""
  }
  validation {
    condition = alltrue([
      for k, v in var.service_plans : (
        v.app_service_environment_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.app_service_environment_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_plans : (
        v.worker_count == null || (v.worker_count >= 1)
      )
    ])
    error_message = "must be at least 1"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_plans : (
        v.maximum_elastic_worker_count == null || (v.maximum_elastic_worker_count >= 0)
      )
    ])
    error_message = "must be at least 0"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_plans : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

