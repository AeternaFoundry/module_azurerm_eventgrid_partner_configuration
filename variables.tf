variable "eventgrid_partner_configurations" {
  description = <<EOT
Map of eventgrid_partner_configurations, attributes below
Required:
    - resource_group_name
Optional:
    - default_maximum_expiration_time_in_days
    - tags
    - partner_authorization (block):
        - authorization_expiration_time_in_utc (optional)
        - partner_name (required)
        - partner_registration_id (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    resource_group_name                     = string
    default_maximum_expiration_time_in_days = optional(number)
    tags                                    = optional(map(string))
    partner_authorization = optional(list(object({
      authorization_expiration_time_in_utc = optional(string)
      partner_name                         = string
      partner_registration_id              = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_configurations : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_configurations : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_configurations : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_configurations : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_configurations : (
        v.default_maximum_expiration_time_in_days == null || (v.default_maximum_expiration_time_in_days >= 1 && v.default_maximum_expiration_time_in_days <= 365)
      )
    ])
    error_message = "must be between 1 and 365"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_configurations : (
        v.partner_authorization == null || alltrue([for item in v.partner_authorization : (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", item.partner_registration_id)))])
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_configurations : (
        v.partner_authorization == null || alltrue([for item in v.partner_authorization : (length(item.partner_name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_configurations : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

