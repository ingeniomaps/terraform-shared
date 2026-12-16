variable "project_id" {
  type        = string
  description = "ID del proyecto de GCP"
}

variable "credentials_file" {
  description = "Ruta al archivo JSON de credenciales de Service Account (opcional). Si no se especifica, se usa GOOGLE_APPLICATION_CREDENTIALS o gcloud auth. Ruta relativa desde la raíz del proyecto o absoluta."
  type        = string
  default     = null
  sensitive   = true
}

variable "bucket_name" {
  type        = string
  description = "Nombre del bucket de estado de Terraform"
}

variable "region" {
  description = "Región de Google Cloud donde se crearán los recursos, por ejemplo, 'us-central1'."
  type        = string
  default     = "us-central1"
}

variable "registry_name" {
  description = "Nombre del repositorio en Artifact Registry. Null = no crear."
  type        = string
  default     = null
}

variable "registry_cleanup_dry_run" {
  description = "Limpieza del registry en modo prueba: registra lo que borraría sin borrar. false = borra."
  type        = bool
  default     = true
}

variable "registry_keep_tag_prefixes" {
  description = "Prefijos de tag que el registry guarda siempre, p. ej. [\"v\"]. Vacío = guarda toda imagen con tag."
  type        = list(string)
  default     = []
}

variable "registry_expire_tag_prefixes" {
  description = "Prefijos de tag que vencen a los registry_expire_days, p. ej. [\"sha-\"]. Vacío = no vence nada."
  type        = list(string)
  default     = []

  validation {
    # Keep wins over delete in Artifact Registry: with every tagged image kept, an expiry would never delete anything.
    condition     = length(var.registry_expire_tag_prefixes) == 0 || length(var.registry_keep_tag_prefixes) > 0
    error_message = "registry_expire_tag_prefixes necesita registry_keep_tag_prefixes: guardando todo, nada vence."
  }
}

variable "registry_expire_days" {
  description = "Días tras los que vence una imagen cuyo tag empieza con registry_expire_tag_prefixes."
  type        = number
  default     = 90

  validation {
    condition     = var.registry_expire_days >= 1 && floor(var.registry_expire_days) == var.registry_expire_days
    error_message = "registry_expire_days es un número entero de días, desde 1."
  }
}
