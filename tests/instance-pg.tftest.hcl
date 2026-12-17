# Un parametro solo de cluster (rds.force_ssl) no debe ir al grupo de instancia.
mock_provider "aws" { alias = "principal" }
mock_provider "aws" { alias = "secondary" }
variables {
  client      = "pragma"
  project     = "sopp"
  environment = "dev"
  service     = "db"
  rds_config  = {
    si = {
      create_global_cluster = false
      engine                = "aurora-postgresql"
      engine_version        = "18.6"
      database_name         = ""
      deletion_protection   = false
      storage_encrypted     = true
      serverless_deploy     = true
      cluster_config = [
        {
          principal                       = true
          region                          = "us-east-1"
          engine_mode                     = "provisioned"
          manage_master_user_password     = true
          master_username                 = "sopp_admin"
          vpc_security_group_ids          = ["sg-0000000000000000a"]
          subnet_ids                      = ["subnet-0000000000000000a", "subnet-0000000000000000b"]
          backup_retention_period         = 7
          skip_final_snapshot             = true
          preferred_backup_window         = "03:00-04:00"
          storage_encrypted               = true
          kms_key_id                      = "arn:aws:kms:us-east-1:700693144401:key/11111111-2222-3333-4444-555555555555"
          port                            = "5432"
          service                         = "db"
          enabled_cloudwatch_logs_exports = ["postgresql"]
          copy_tags_to_snapshot           = true
          cluster_parameter = {
            family      = "aurora-postgresql18"
            description = "cluster"
            parameters  = [{ name = "rds.force_ssl", value = "1", apply_method = "immediate" }]
          }
          cluster_scaling_configuration = {
            min_capacity             = 0.5
            max_capacity             = 4
            seconds_until_auto_pause = 3600
          }
          instance_parameter = {
            family     = "aurora-postgresql18"
            parameters = []
          }
          cluster_instances = [
            {
              record_id                             = "instance-1"
              instance_class                        = "db.serverless"
              publicly_accessible                   = false
              auto_minor_version_upgrade            = true
              performance_insights_enabled          = true
              performance_insights_retention_period = 7
              monitoring_interval                   = 0
            }
          ]
        }
      ]
    }
  }
}
run "sin_parametros_de_instancia" {
  command = plan
  assert {
    condition     = length(aws_rds_cluster_parameter_group.principal_parameter) == 1
    error_message = "El grupo del cluster se crea con rds.force_ssl."
  }
  assert {
    condition     = length(aws_db_parameter_group.principal_parameter) == 0
    error_message = "Sin parametros de instancia no se crea el grupo de instancia."
  }
}
run "con_parametros_de_instancia" {
  command = plan
  variables {
    rds_config = {
    si = {
      create_global_cluster = false
      engine                = "aurora-postgresql"
      engine_version        = "18.6"
      database_name         = ""
      deletion_protection   = false
      storage_encrypted     = true
      serverless_deploy     = true
      cluster_config = [
        {
          principal                       = true
          region                          = "us-east-1"
          engine_mode                     = "provisioned"
          manage_master_user_password     = true
          master_username                 = "sopp_admin"
          vpc_security_group_ids          = ["sg-0000000000000000a"]
          subnet_ids                      = ["subnet-0000000000000000a", "subnet-0000000000000000b"]
          backup_retention_period         = 7
          skip_final_snapshot             = true
          preferred_backup_window         = "03:00-04:00"
          storage_encrypted               = true
          kms_key_id                      = "arn:aws:kms:us-east-1:700693144401:key/11111111-2222-3333-4444-555555555555"
          port                            = "5432"
          service                         = "db"
          enabled_cloudwatch_logs_exports = ["postgresql"]
          copy_tags_to_snapshot           = true
          cluster_parameter = {
            family      = "aurora-postgresql18"
            description = "cluster"
            parameters  = [{ name = "rds.force_ssl", value = "1", apply_method = "immediate" }]
          }
          cluster_scaling_configuration = {
            min_capacity             = 0.5
            max_capacity             = 4
            seconds_until_auto_pause = 3600
          }
          instance_parameter = {
            family     = "aurora-postgresql18"
            parameters = [{ name = "log_min_duration_statement", value = "1000", apply_method = "immediate" }]
          }
          cluster_instances = [
            {
              record_id                             = "instance-1"
              instance_class                        = "db.serverless"
              publicly_accessible                   = false
              auto_minor_version_upgrade            = true
              performance_insights_enabled          = true
              performance_insights_retention_period = 7
              monitoring_interval                   = 0
            }
          ]
        }
      ]
    }
  }
  }
  assert {
    condition     = length(aws_db_parameter_group.principal_parameter) == 1
    error_message = "Con parametros de instancia se crea el grupo de instancia."
  }
  assert {
    condition     = [for p in aws_db_parameter_group.principal_parameter["si-us-east-1-0"].parameter : p.name] == ["log_min_duration_statement"]
    error_message = "El grupo de instancia lleva solo los parametros de instancia, no rds.force_ssl."
  }
}
