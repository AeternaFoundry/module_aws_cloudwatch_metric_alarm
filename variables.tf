variable "cloudwatch_metric_alarms" {
  description = <<EOT
Map of cloudwatch_metric_alarms, attributes below
Required:
    - alarm_name
Optional:
    - actions_enabled
    - alarm_actions
    - alarm_description
    - comparison_operator
    - datapoints_to_alarm
    - dimensions
    - evaluate_low_sample_count_percentiles
    - evaluation_interval
    - evaluation_periods
    - extended_statistic
    - insufficient_data_actions
    - metric_name
    - namespace
    - ok_actions
    - period
    - region
    - statistic
    - tags
    - tags_all
    - threshold
    - threshold_metric_id
    - treat_missing_data
    - unit
    - evaluation_criteria (block):
        - promql_criteria (required, block):
            - pending_period (optional)
            - query (required)
            - recovery_period (optional)
    - metric_query (block):
        - account_id (optional)
        - expression (optional)
        - id (required)
        - label (optional)
        - metric (optional, block):
            - dimensions (optional)
            - metric_name (required)
            - namespace (optional)
            - period (required)
            - stat (required)
            - unit (optional)
        - period (optional)
        - return_data (optional)
    - warm_up_configuration (block):
        - only_start_evaluating_after_warm_up_period_ends (optional)
        - warm_up_period_duration_in_minutes (required)
EOT

  type = map(object({
    alarm_name                            = string
    actions_enabled                       = optional(bool)
    alarm_actions                         = optional(set(string))
    alarm_description                     = optional(string)
    comparison_operator                   = optional(string)
    datapoints_to_alarm                   = optional(number)
    dimensions                            = optional(map(string))
    evaluate_low_sample_count_percentiles = optional(string)
    evaluation_interval                   = optional(number)
    evaluation_periods                    = optional(number)
    extended_statistic                    = optional(string)
    insufficient_data_actions             = optional(set(string))
    metric_name                           = optional(string)
    namespace                             = optional(string)
    ok_actions                            = optional(set(string))
    period                                = optional(number)
    region                                = optional(string)
    statistic                             = optional(string)
    tags                                  = optional(map(string))
    tags_all                              = optional(map(string))
    threshold                             = optional(number)
    threshold_metric_id                   = optional(string)
    treat_missing_data                    = optional(string)
    unit                                  = optional(string)
    evaluation_criteria = optional(object({
      promql_criteria = object({
        pending_period  = optional(number)
        query           = string
        recovery_period = optional(number)
      })
    }))
    metric_query = optional(list(object({
      account_id = optional(string)
      expression = optional(string)
      id         = string
      label      = optional(string)
      metric = optional(object({
        dimensions  = optional(map(string))
        metric_name = string
        namespace   = optional(string)
        period      = number
        stat        = string
        unit        = optional(string)
      }))
      period      = optional(number)
      return_data = optional(bool)
    })))
    warm_up_configuration = optional(object({
      only_start_evaluating_after_warm_up_period_ends = optional(bool)
      warm_up_period_duration_in_minutes              = number
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.alarm_description == null || (length(v.alarm_description) >= 0 && length(v.alarm_description) <= 1024)
      )
    ])
    error_message = "must be between 0 and 1024 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        length(v.alarm_name) >= 1 && length(v.alarm_name) <= 255
      )
    ])
    error_message = "must be between 1 and 255 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.datapoints_to_alarm == null || (v.datapoints_to_alarm >= 1)
      )
    ])
    error_message = "must be at least 1"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.evaluate_low_sample_count_percentiles == null || (contains([for v in ["evaluate", "ignore"] : lower(v)], lower(v.evaluate_low_sample_count_percentiles)))
      )
    ])
    error_message = "must be one of: \"evaluate\", \"ignore\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.evaluation_criteria == null || (v.evaluation_criteria.promql_criteria.pending_period == null || (v.evaluation_criteria.promql_criteria.pending_period >= 0 && v.evaluation_criteria.promql_criteria.pending_period <= 86400))
      )
    ])
    error_message = "must be between 0 and 86400"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.evaluation_criteria == null || (length(v.evaluation_criteria.promql_criteria.query) >= 1 && length(v.evaluation_criteria.promql_criteria.query) <= 10000)
      )
    ])
    error_message = "must be between 1 and 10000 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.evaluation_criteria == null || (v.evaluation_criteria.promql_criteria.recovery_period == null || (v.evaluation_criteria.promql_criteria.recovery_period >= 0 && v.evaluation_criteria.promql_criteria.recovery_period <= 86400))
      )
    ])
    error_message = "must be between 0 and 86400"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.evaluation_interval == null || ((contains([10, 20, 30], v.evaluation_interval)) || ((v.evaluation_interval % 60) == 0))
      )
    ])
    error_message = "any of: must be one of: 10, 20, 30; must be divisible by 60"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.evaluation_periods == null || (v.evaluation_periods >= 1)
      )
    ])
    error_message = "must be at least 1"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.extended_statistic == null || (can(regex("^((p|(tm)|(wm)|(tc)|(ts))((\\d{1,2}(\\.\\d{1,2})?)|(100))|(IQM)|(((TM)|(WM)|(PR)|(TC)|(TS)))\\((\\d+(\\.\\d+)?%?)?:(\\d+(\\.\\d+)?%?)?\\))$", v.extended_statistic)))
      )
    ])
    error_message = "invalid statistic, see: https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/Statistics-definitions.html"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.metric_query == null || alltrue([for item in v.metric_query : (item.metric == null || ((contains([1, 5, 10, 20, 30], item.metric.period)) || ((item.metric.period % 60) == 0)))])
      )
    ])
    error_message = "any of: must be one of: 1, 5, 10, 20, 30; must be divisible by 60"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.metric_query == null || alltrue([for item in v.metric_query : (item.period == null || ((contains([1, 5, 10, 20, 30], item.period)) || ((item.period % 60) == 0)))])
      )
    ])
    error_message = "any of: must be one of: 1, 5, 10, 20, 30; must be divisible by 60"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.period == null || ((contains([10, 20, 30], v.period)) || ((v.period % 60) == 0))
      )
    ])
    error_message = "any of: must be one of: 10, 20, 30; must be divisible by 60"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.threshold_metric_id == null || (length(v.threshold_metric_id) >= 1 && length(v.threshold_metric_id) <= 255)
      )
    ])
    error_message = "must be between 1 and 255 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.treat_missing_data == null || (contains([for v in ["breaching", "ignore", "missing", "notBreaching"] : lower(v)], lower(v.treat_missing_data)))
      )
    ])
    error_message = "must be one of: \"breaching\", \"ignore\", \"missing\", \"notBreaching\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cloudwatch_metric_alarms : (
        v.warm_up_configuration == null || (v.warm_up_configuration.warm_up_period_duration_in_minutes >= 1 && v.warm_up_configuration.warm_up_period_duration_in_minutes <= 2880)
      )
    ])
    error_message = "must be between 1 and 2880"
  }
  # Note: 15 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

