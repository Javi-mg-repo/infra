# 🚀 Infraestructura de Azure con Terraform

Este repositorio contiene todo el código **Terraform** necesario para aprovisionar y gestionar la infraestructura en **Microsoft Azure** para nuestro proyecto. Aquí definimos y mantenemos los recursos de la nube mediante **Infraestructura como Código (IaC)**, asegurando un despliegue consistente y reproducible a otros entornos: **Producción**, **Preproducción** y **Desarrollo**.

---

## 🎯 Propósito del Repositorio

El objetivo principal de este repositorio es:

* **Definir la Infraestructura (IaaS):** Especificar de manera declarativa los recursos de Azure que nuestro proyecto requiere, como **Grupos de Recursos**, **Azure Container Registry (ACR)** y **Azure Container Instances (ACI)**, entre otros.
* **Automatización:** Permitir el aprovisionamiento y la actualización automatizada de estos recursos a través de pipelines de CI/CD, eliminando la necesidad de configuraciones manuales.
* **Consistencia y Replicabilidad:** Asegurar que los entornos (desarrollo, producción, etc.) sean idénticos y puedan ser recreados en cualquier momento.
* **Control de Versiones:** Mantener un historial completo de todos los cambios en la infraestructura, facilitando la auditoría y la reversión a estados anteriores si fuera necesario.

---

## ☁️ Tecnologías Utilizadas

* **Terraform:** Herramienta de IaC de HashiCorp para definir, previsualizar y aprovisionar infraestructura en la nube.
* **Microsoft Azure:** Plataforma de servicios en la nube donde se desplegarán nuestros recursos.
* **GitHub Actions:** Utilizado para automatizar los procesos de despliegue y validación de nuestra infraestructura Terraform.

---

## 🛠️ Estructura del Repositorio

```
├── .github/workflows/
│   └── main.yml        # Workflow de GitHub Actions para Terraform (plan, apply)
├── modules/            
├── environments/
│   └── dev_main.tf     # Configuración específica para el entorno de desarrollo
│
└── README.md
```