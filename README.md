# AZ-900 Certification

This repository contains notes and learnings from the DIO AZ-900 Certification Bootcamp.

## Table of Contents

- [Lessons Learned](#lessons-learned)
  - [Cloud Computing](#cloud-computing)
  - [Cloud Types](#cloud-types)
  - [Comparison Between Cloud Models](#comparison-between-cloud-models)
  - [CapEx vs. OpEx](#capex-vs-opex)
  - [Cloud Benefits](#cloud-benefits)
  - [Virtual Machines & Local Lab](#virtual-machines--local-lab-floci-az)
  - [Storage & Local Lab (Floci-AZ)](#storage--local-lab-floci-az)
  - [Governance & Compliance on Azure](#governance--compliance-on-azure)

## Lessons Learned

During this bootcamp, up to the last update of this README file, several core concepts regarding Cloud Computing were covered - describing it as a virtualized data center comprising services, resources, and applications.

### Cloud Computing

Cloud computing is the delivery of computing services over the internet -  including data storage, servers, databases, networking, and software -  enabling faster innovation, flexible resources, and economies of scale.

This model is especially beneficial for companies that need to provision and scale resources rapidly.

#### Cloud Types

- **Private Cloud:** The organization creates and maintains its own cloud environment within its local data center. The company is fully responsible for operating the services, and external users do not have access.

- **Public Cloud:** This type of cloud delivers computing resources over the internet to multiple organizations. Data centers are globally distributed to deliver the resources. The key features of a public cloud are: belonging to a cloud service or hosting provider; supplying resources and services to numerous organizations and users; and being accessed through a secure connection (usually over the internet).

- **Hybrid Cloud:** Uses both on-premises infrastructure (private cloud) and public cloud, allowing seamless communication and data sharing between the two environments.

- **Multicloud:** The use of two or more public clouds from different providers, such as AWS, Azure, and GCP. Private clouds can also be part of a multicloud architecture.

#### Comparison Between Cloud Models

- **Public Cloud:** There is no upfront expense (CapEx) required to scale. Applications can be provisioned and de-provisioned rapidly, organizations pay only for what they use, and the provider handles physical responsibilities such as electricity, cooling, and hardware security.

- **Private Cloud:** Organizations have full control over resources and security. They are fully responsible for maintaining and updating the hardware and managing the data center.

- **Hybrid Cloud:** Organizations choose where they want to execute their applications while maintaining full control over security, compliance, and legal requirements. This model offers the highest operational flexibility.

#### CapEx vs. OpEx

- **Capital Expenditure (CapEx):** The initial monetary expense associated with physical infrastructure. This type of expense typically depreciates in value over time.

- **Operational Expenditure (OpEx):** Ongoing spending on products and services as needed, billed immediately and based on actual consumption.

- **Consumption-Based Model:** Cloud service providers operate on a consumption-based model, meaning end users pay only for the exact resources they use. This provides high precision regarding expenses due to individual pricing for services and consumption-based billing.

## Cloud Benefits

The cloud provides numerous benefits for its users. Among the benefits there are

1. [High Availability](#high-availability)
2. [Scalability](#scalability)
3. [Elasticity](#elasticity)
4. [Global Scale, Resilience & Reliability](#global-scale-resilience--reliability)
5. [Predictability](#predictability)
6. [Security & Cloud Models](#security--cloud-models)
7. [Governance & Compliance](#governance--compliance)
8. [Manageability](#manageability)
9. [Virtual Machines & Local Lab (Floci-AZ)](#virtual-machines--local-lab-floci-az)
10. [Storage & Local Lab (Floci-AZ)](#storage--local-lab-floci-az)
11. [Cost Management on Azure](#cost-management-on-azure)

### High Availability

High Availability refers to a system design to run continuously and remain accessible from anywhere. Its resources are always available whenever needed.
It ensures that users always experience optimal service quality aligned with the *Service Level Agreement* (SLA).
High availability focuses on guaranteeing maximum uptime, regardless of any interruptions or events that may occur. If the SLA is not met by the cloud provider, a credit voucher will be provided.
To achieve high availability and remain resilient against scheduled interruptions or unexpected events, the cloud provider offers a *Disaster Recovery* service. Additionally, cloud users can scale horizontally, distributing their services across multiple global regions.

### Scalability

Scalability refers to the ability to adjust resources to meet fluctuating demands, meaning you can add more resources to effectively handle higher workloads.
Another benefit of scalability is that you never pay more than necessary for cloud services. Because the cloud operates on a consumption-based model, you are only billed for what you actually use.
If demand decreases, resources can also be scaled down, which consequently reduces your costs.
There are two main scalability approaches:

- **Scaling up (Vertical Scaling)**: Increasing the capacity of and existing resource by adding more processing power such as vCPUs or RAM.
- **Scaling out (Horizontal Scaling)**: Adding more virtual machines ([Virtual Machines & Local Lab](#virtual-machines--local-lab-floci-az)) to distribute the load.

### Elasticity

Elasticity has a definition similar to scalability, but it specifically focuses on handling unexpected demand spikes. In this scenario, resources can be scaled - either automatically or manually - to meet that sudden demand.
Unlike scalability, elasticity involves unpredictable scenarios where there is no prior notice of when or how much capacity will be needed to grow.
The environment can also be scaled based on a real-time request. For example, you can provision more virtual machines ([Virtual Machines & Local Lab](#virtual-machines--local-lab-floci-az)) or Docker containers through horizontal expansion. Conversely, when demand or requests experience a significant drop, those added resources can be reduced horizontally (manually or automatically).

#### Comparison: Scalability vs. Elasticity

##### 1. Scalability (The Capability)

Scalability is an architectural characteristic of a system. It defines whether your system can handle an increasing workload - either bu increasing the size of a single server (scale up/vertically) or by adding more server (scaling out/horizontally);

- **Focus**: Being prepared for medium- and long-term growth.
- **How it usually happens:** Often involves planning or manual intervention (e.g., noticing your website traffic has doubled over the past 6 months and deciding to upgrade your cloud server).

##### 2. Elasticity (Automation & Dynamism)

Elasticity goes a step beyond scalability; it introduces real-time automation. An elastic system can detect sudden traffic spikes, automatically provision more resources within minutes and - most importantly - decommission those resources as soon as the spike passes, ensuring you don't pay for idle capacity.

- **Focus**: Instantly adapting to short-term, unpredictable demand fluctuations.
- **How it usually happens:** 100% automated via scaling policies (Auto Scaling).

##### Practical Examples

1. **Scalability Example**
Imagine a tax return filing system. Every year, it is widely known that traffic surges drastically in April. The IT team plans ahead and, either manually or via scheduled maintenance, upgrades the database server to a more powerful machine (with more RAM and CPU) for that month. This is vertical scaling (scalability).
2. **Elasticity Example**
Imagine an e-commerce website where a surprise social media post makes a product go viral overnight. Within 5 minutes, active users jump from 100 to 10,000 simultaneously. The cloud provider detects the CPU spike, automatically spins up 10 new instances (containers/virtual machines) to share the load, and 2 hours later - once the traffic dies down - automatically shuts them all down, returning infrastructure costs to baseline. This is elasticity.

##### Comparison Table

| Criteria          | Scalability                                               | Elasticity                                                                                                    |
|-------------------|-----------------------------------------------------------|---------------------------------------------------------------------------------------------------------------|
| Main Focus        | Handling gradual or long-term workload growth             | Adapting rapid, sudden, and unpredictable short-term fluctuations                                             |
| Automation Level  | Often requires manual planning or human intervention      | Fully automated (scales up and down on its own)                                                               |
| Primary Dimension | Can be vertical (upsizing) or horizontal (adding servers) | Predominantly horizontal (adding/removing instances dynamically)                                              |
| Cost Optimization | Prevents permanent over-provisioning (pays-as-you-go)     | Maximizes savings by turning off resources the exact moment they are no long needed                           |
| Analogy           | Buying pants with spandex (they stretch to fit better)    | A rubber band that stretches when pulled hard and snaps back to its original size automatically when released |

### Global Scale, Resilience & Reliability

This is closely related to **resilience**. Due to its decentralized architecture, the cloud naturally supports a reliable and resilient infrastructure, allowing users to deploy resources across multiple global regions.
Thanks to **global scale**, even if a catastrophic event occurs in one specific region, other regions will remain up and running.
Additionally, it allows you to easily set up **Disaster Recovery (DR)** environments and data replication strategies.

### Predictability

Predictability in the cloud allows you to move forward with confidence, whether regarding performance or costs.
Both aspects are guided and supported by the **Microsoft Azure Well-Architected Framework**.

### Security & Cloud Models

The cloud offers security tools that fulfill customers' needs, but it is important remember that the implementation of many of these tools must be performed by the customer itself (Shared Responsibility Model).

#### Infrastructure as a Service (IaaS)

If you require maximum security control, IaaS provides the underlying physical resources while allowing you to fully manage the operating systems and installed software, including applying patches and handling maintenance.

#### Platform as a Service (PaaS) & Software as a Service (SaaS)

If you prefer patch management and maintenance to be handled automatically, PaaS or SaaS implementations are often the best cloud strategies for this scenario.

### Governance & Compliance

Cloud-based auditing helps identify any resources that are out of compliance with corporate standards and provides remediation strategies.
For instance, it is possible to block resource creation in specific global regions. These solutions rely on rule-based models that must be followed, such as company policies or governmental regulations applicable to the company's industry.
Establishing governance presence as early as possible ensures your cloud environment remains up-to-date, secure, and well-managed.

### Manageability

One of the primary benefits of cloud computing is its robust manageability options, which significantly streamline administration for cloud users.
There are two main perspectives or approaches to manageability in the cloud:

1. **Management of the cloud**
Refers to configuring and managing cloud resources themselves (such as scaling, provisioning, monitoring, and updating virtual machines or services).
2. **Management in the cloud**
Refers to how you interact with and manage the cloud environment using developer portals, command-line interfaces (CLI), templates (Infrastructure as a Code), and automation tools provided by the cloud vendor.

## Virtual Machines & Local Lab (Floci-AZ)

This section documents the step-by-step procedure implemented to set up, configure, and operate a local Azure emulation environment using **Floci-AZ** on a Debian host, detailing custom cloud registration and resource group creation via direct REST API calls.

### 1. Custom Cloud Registration in Azure CLI

By default, the Azure CLI points to Microsoft's global production endpoints. Registering and setting a custom cloud named `floci-local` redirects the Azure Resource Manager (ARM) scope and metadata to the emulator container's local port (`4577`).

```bash
az cloud register \
  --name floci-local \
  --endpoint-resource-manager http://localhost:4577 \
  --endpoint-active-directory http://localhost:4577

az cloud set --name floci-local
```

### 2. Creating the Resource Group (`Lab_Dio`) via HTTP POST

Because internal MSAL token validation in the Azure CLI restricts standard `az login` flows in purely emulated local HTTP environments, resource provisioning was executed directly via direct HTTP REST requests.
The `POST` method was sent to the emulator's official subscription ID(`00000000-0000-0000-0000-000000000001`), establishing the logical container `Lab_Dio` in the `eastus` region and return a `Succeeded` provisioning state for immediate UI synchronization (`/_floci/ui`).

```bash
curl -X PUT "http://localhost:4577/subscriptions/00000000-0000-0000-0000-000000000001/resourcegroups/Lab_Dio?api-version=2021-04-01" \
  -H "Content-Type: application/json" \
  -d '{
    "location": "eastus"
  }'
```

### 3. Visual Validation (Floci-AZ UI)

Below are screenshots demonstrating the Floci-AZ environment and the created resource group:
*Figure 1: Custom cloud setup and initialization in Floci-AZ.*
![Virtual Machine Creation](images/VM_creation.png)
*Figure 2: Resource group successfully provisioned and displayed in the Floci-AZ dashboard.*
![Virtual Machine Dashboard](images/VM_dashboard.png)

### 4. Creating a Database Server (PaaS Simulation)

In alignment with the **Platform as a Service (PaaS)** model - where underlying server infrastructure is abstracted away - the database instance in Floci-AZ was provisioned by selecting the PostgreSQL engine directly, leveraging a local PostgreSQL image already cached in `docker images`.

After provisioning the instance (Figure 3), it appeared immediately on the dashboard ready for connections (Figure 4). To validate that the service was set up correctly, test queries were executed directly through the Floci-AZ UI against both the `postgres` and `template1` databases (Figures 5 and 6).

*Figure 3: Database setup and initialization in Floci-AZ.*
![Database Creation](images/DB_creation.png)

*Figure 4: Database successfully provisioned and displayed in the Floci-AZ dashboard.*
![Database Dashboard](images/DB_dashboard.png)

*Figure 5: Test query executed against the `postgres` database.*
![Database Query on Postgres Database](images/DB_query_on_postgres_database.png)

*Figure 6: Test query executed against the `template1` database.*
![Database Query on Template1 Database](images/DB_query_on_template1_database.png)

### 5. Creating a Virtual Network (VNet)

The networking architecture was designed ensuring that the VNet CIDR acts as the encompassing container (`/16`), while the database subnet acts as the contained segment (`/24`), respecting Azure's minimum allocation and spacing rules.

To properly plan the IP capacity, the address calculation accounts for both standard IP boundaries (network and broadcast addresses) and Azure's internal reservation policy (which reserves the first 4 and the last IP in every subnet, totaling 5 reserved IPs).

| Scope                           | CIDR Block  | Total IPs (2^(32-n)) | Available IPs (Minus Network & Broadcast) | Usable IPs in Azure (Minus 5 Reserved IPs) |
|---------------------------------|-------------|----------------------|-------------------------------------------|--------------------------------------------|
| Virtual Network (VNet)         | 10.0.0.0/16 | 65,536               | 66,534                                    | 65,351                                     |
| Database Subnet (snet-database) | 10.0.1.0/24 | 256                  | 254                                       | 251                                        |

*Figure 7: Virtual Network setup in Floci-AZ.*
![VNet Creation](images/VNet_creation.png)

*Figure 8: Virtual Network successfully created and displayed in the Floci-AZ dashboard.*
![VNet Dashboard](images/VNet_dashboard.png)

*Figure 9: Details of the Virtual Network.*
![VNet details](images/VNet_details.png)

## Utilities & Automation Scripts

To streamline IP capacity planning and respect Azure's specific reservation rules (such as the 5 reserved IPs per subnet) directly from the terminal, a custom Bash utility was developed: `cidr_calculator.sh`.

### Usage

Make sure the script has execution permissions:

```bash
chmod +x ./scripts/cidr_calculator.sh
```

You can pass either a full CIDR block or just the prefix number:

```bash
./scripts/cidr_calculator.sh 10.0.1.0/24
```

Or simply:

```bash
./scripts/cidr_calculator.sh 24
```

## Storage & Local Lab (Floci-AZ)

### 1. Azure Blob Storage (Container: `stlabaz900`)

Blob storage serves as the primary repository for unstructured digital assets.

| Provisioning Form                                | Container Dashboard                                         |
| ------------------------------------------------ | ----------------------------------------------------------- |
| [Blob Container](images/stlabaz900_creation.png) | [Blob Container Dashboard](images/stlabaz900_dashboard.png) |

**Object Upload && File Inspection:** [Blob Container Inspection](images/stlabaz900_file.png)

---

### 2. Azure Table Storage (Table: `tabelaclientes`)

Table storage manages structured NoSQL key-attribute records without requiring predefined schemas.

| Table Provisioning Form                          | Active Table Dashboard                                      |
| ------------------------------------------------ | ----------------------------------------------------------- |
| [Table Storage](images/tabclientes_creation.png) | [Table Storage Dashboard](images/tabclientes_dashboard.png) |

---

### 3. Azure Queue Storage (Queue: `pedidos-processamento`)

Queue storage facilitates reliable, asynchronous messaging between distributed components to decouple application workflows.

| Queue Provisioning Form                            | Active Queue Dashboard                              |
| -------------------------------------------------- | --------------------------------------------------- |
| [Queue Storage](images/pedidos_queue_creation.png) | [Queue Storage](images/pedidos_queue_dashboard.png) |

---

## Public Access Endpoints

Each Azure Storage service exposes a public REST endpoint constructed using the Storage Account name:

- **Blob Service Endpoint:** `https://<storage-account-name>.blob.core.windows.net`
- **File Service Endpoint:** `https://<storage-account-name>.file.core.windows.net`
- **Queue Service Endpoint:** `https://<storage-account-name>.queue.core.windows.net`
- **Table Service Endpoint:** `https://<storage-account-name>.table.core.windows.net`

## Access, Identity and Security

### Identities

To manage these three pillars, Microsoft offers a directory service on Azure's, including **Microsoft Entra ID** abd **Microsoft Entra Domain Services**.
It is also possible to use the authentication methods available on Azure, such as SSO (Single-Sign On), MFA (Multi-Factor Authentication) and login without password using Microsoft Hello.
To prevent that outside users such as a third-party company that needs to perform an audit on the cloud or a consultancy company uses the private cloud, it is possible to use external identities and create guests access on Azure.

### Access

Regarding access on Azure, it is possible to use the **Conditional Access** of Microsoft Entra to set up what each user can view or access on the cloud.
Taking a step deeper, it is possible to add a more fine-grained layer using **RBAC** (Role-Based Access Control) which will allow to set up what each user, resource group or signature can view, edit, add or remove on Azure.

### Security

Cloud security is based on the **Zero Trust Concept** that has the following premises:

- Verify explicitly: Never trust by default; always authenticate and authorize every access request.
- Use least privilege access: Grant users only the minimum permissions needed to perform their tasks.
- Continuous validation: Regularly review and validate whether existing user permissions are still necessary.
- Assume breach: Minimize the blast radius to prevent unauthorized access, lateral movement, and intentional data leaks.

**Defense in Depth** is a cloud security approach based on layered protection. Instead of relying on a single security control, it applies multiple layers of defense—covering network, identity and authentication, application/web, and data - so that if one control fails, subsequent layers help contain the threat.

**Microsoft Defender for Cloud** is a cloud-native, customizable security solution designed for Cloud Security Posture Management (CSPM) and Cloud Workload Protection (CWPP). Operating as a hybrid and multicloud platform, it provides centralized visibility, threat protection, and security recommendations across Azure, on-premises environments, AWS, and GCP.

## Microsoft Entra ID

Microsoft Entra ID is Microsoft Azure's cloud-based identity and access management (IAM) service. It acts as a directory service that enables users to sign in to Microsoft cloud services, third-party SaaS apps, and custom-developed applications, centralizing identity control and governance.

Unlike traditional on-premises directories, Entra ID relies on modern web-based authentication protocols (such as OAuth 2.0, OpenID Connect, and SAML) rather than legacy protocols like LDAP, Kerberos, or NTLM. Key capabilities include:

- Authentication: Employees sign in to securely access cloud resources.
- Single Sign-On (SSO): Users log in once to access multiple applications.
- Application Management: Centralized control over cloud and custom apps.
- Business-to-Business (B2B): Secure collaboration with external partners and guest users.
- Device Management: Registration and compliance enforcement for corporate and personal devices.

In hybrid scenarios with an on-premises Active Directory (AD) - which relies on LDAP, Kerberos, and NTLM locally—identities are synchronized to Microsoft Entra ID in the background using Microsoft Entra Connect over secure HTTPS connections.

## Authentication and Authorization

### Authentication

Authentication (AuthN) is the process of verifying the identity of a person, service, or application requesting access to a resource. It establishes the foundation for secure identity and access control by:

1. Identifying the entity requesting access.
2. Validating legitimate credentials (such as a username and password).

For example, signing in to the Azure Portal is an authentication process—Azure checks if the credentials exist and are valid. However, authentication does not define what the user can create, view, modify, or delete; permissions and access levels are handled by [Authorization](#authorization).

### Authorization

Authorization determines the access level of an authenticated person or service and defines which data they can access and what they can do with it (in Azure, this is typically managed through Role-Based Access Control - RBAC).

## Multi-Factor Authentication

Multi-Factor Authentication (MFA) adds an extra layer of security to identities by requiring two or more verification factors to complete authentication.

MFA is based on three core categories:

1. **Something you know**: A password, PIN, or security question.
2. **Something you have**: A trusted mobile device (authenticator app/SMS), smart card, or hardware security key.
3. **Something you are**: Biometric verification (such as a fingerprint or facial recognition) or digital certificate.

## B2B from Microsoft Entra External ID

**External identities** represent people, devices, or services outside your organization. Instead of creating new credentials in your directory, external users sign in using their existing accounts and are added to your tenant as **guests users** with limited permissions.

### B2B Collaboration

**B2B Collaboration** enables secure sharing of applications and Azure resources with external partners, vendors, and contractors:

- **Bring Your Own Identity**: Users authenticated with their existing work/school account (another Microsoft Entra tenant) or social/third-party identity providers (such as Google, Facebook, or SAML/OAuth providers).
- **Onboarding**: Access is provisioned via direct **invitation** or **self-serving sign-up** into your tenant.

## B2C in Azure AD External Identities

**Azure AD B2C (Business-to-Consumer)** is a Customer Identity and Access Management (CIAM) solution designed for external consumers of your published web and mobile applications.

- **Identity Providers**: Consumers can authenticate using social accounts (Google, Facebook), local app accounts, or third-party SAML/OAuth providers.
- **Authentication Experience**: Access is controlled through configurable sign-up and sing-in user flow and custom policies inside a separate Azure AD B2C tenant, keeping consumer identities isolated from your corporate environment.

## Conditional Access

**Conditional Access** is a Microsoft Entra feature that evaluates signals to enforce organizational access policies (acting like an automated if-then statement: if a signal condition is met, then an action such as blocking access or requiring MFA is triggered).

Core signals evaluated:

1. User or group membership
2. IP location
3. Device state/compliance
4. Target application
5. Risk detection

By combining theses signals, Conditional Access provides fine-grained protection beyond basic MFA - for instance, automatically blocking sign-in attempts that originate from unusual IP range or outside standard working hours.

## Role-Based Access Control (RBAC)

**Azure RBAC** is an authorization system built on Azure Resource Manager (ARM) that provides **fine-grained access management** for Azure resources. It enforces the principle of least privilege, ensuring users only have the permissions required to perform their tasks, and requires ongoing monitoring.

**Core Benefits**:

- **Fine-grained access control**: Define exact actions allowed on specific resources.
- **Segregation of duties**: Divide responsibilities across teams safely.
- **Portal and resource governance**: Manage access to both Azure portal and underlying resources

### Scope and Inheritance (Top-to-Bottom)

Access is assigned by linking a **Security Principal** (user, group, or application in Microsoft Entra ID) to a **Role** at a specific **Scope** (Management Group, Subscription, Resource Group, or single Resource). Because permissions flow from top to bottom, permissions assigned at a parent scope (such as a Subscription or Resource Group) are automatically inherited by all child resource beneath it.

## Zero Trust

Unlike the **Classical Approach** - which relies on perimeter security by assuming everything inside of a "safe" corporate network can be trusted - **Zero Trust** protects assets regardless of where they are located through a central security policy.

The Zero Trust model is built on three core principles:

1. **Verify Explicitly**: Always authenticated and authorize based on all available data points (such as user identity, location, device health, service/workload, and data classification).
2. **Use least privilege access**: Limit user access with Just-In-Time (JIT) and Just-Enough-Access (JEA) policies to minimize risk.
3. **Assume breach**: Operate under the assumption that a breach has already occurred or will occur, minimizing the blast radius through micro-segmentation and end-to-end encryption.

## Defense in Depth (Seven-Layer Protection)

**Defense in Depth** uses a layered security approach to protect data and systems.
If an attacker breaches one layer, subsequent layers contain the threat and prevent unauthorized access to the core data.

1. **Physical Security**: Safeguards physical datacenter buildings and hardware.
2. **Identity and Access**: Enforces authentication, authorization, and least-privilege access control.
3. **Perimeter**: Uses perimeter defenses (such as Azure DDoS protection and firewalls) to filter malicious external traffic.
4. **Network**: Limits connectivity and segments resources (e.g. VNets, subnets, NSGs) to prevent lateral movement.
5. **Compute**: Hardens VMs and hosts through OS updates, antimalware, and restricting direct internet exposure.
6. **Application**: Ensure applications are designed securely and free of code vulnerabilities.
7. **Data**: Protects the confidentiality and integrity of business and customer data at rest and in transit.

While the cloud provider supplies the security tools and physical protections, the cloud customer is responsible for properly configuring resources and securing applications and data.

## Microsoft Defender For Cloud

**Microsoft Defender for Cloud** is a cloud-native security monitoring tool that protects workloads across Azure, on-premises datacenters, AWS, and GCP.
It delivers continuous visibility into threats, tracks suspicious sing-in attempts and their sources, performs vulnerability assessments, and provides guided remediation steps.
Plans can be enabled granularly per resource layer - such as servers, databases, and storage accounts.

### Core Features

- **Security Recommendations**: Continuously assesses posture and provides remediation guidance
- **Threat & Malware Protection**: Detects and blocks malware and active attacks across workloads
- **Just-In-Time (JIT) VM Access**: Locks down inbound traffic to management ports (such as SSH and RDP) and opens them only when needed for a limited time

## Cost Management on Azure

### Directly Related Cost Factors

#### Resource Type

Costs are specific to each resource. Therefore, the usage that a meter tracks and the number of meter associated with a resource depend on the resource type.

Even within the same resource family, different categories (or tiers) affect the final price.

#### Consumption

In a **consumption-based** model, consumption is one of the primary cost drivers.

There are two main payment options:

1. **Pay-As-You-Go**: Billing is based strictly on actual usage.
2. **Reservations**: You commit to using a resource for a specific period. For example, if you deploy a virtual machine for a long-running production environment and commit to a 1-year term, a significant discount is applied, generating long-term savings.

#### Maintenance

Monitoring your Azure usage and maintaining your environment helps to identify and reduce unnecessary costs - such as shutting down unused or underutilized virtual machines.

Maintenance also includes shutting down virtual machines during off-hours and reviewing VM sizes/tiers to ensure they match the actual workload. If a machine tier is larger than what is required for the workload, you can downgrade (right-size) it to save money.

#### Geographic Region

Geographic regions directly affect resource pricing and overall Azure costs. The same resource can cost different amounts depending on the region, partly due to local taxes imposed by governments.

#### Network Traffic

While some inbound (ingress) data transfers are free, outbound (egress) data transfers and traffic between Azure resources are billed based on billing zones.

Transferring data between geographic regions - for example, from Brazil to Europe or the USE - incurs costs that must be evaluated. Application communication across multiple endpoints can also generate network charges.

#### Subscription

The subscription type and configuration can also affect costs. For example, a free trial lets you explore select Azure resources at no cost.

Contracts can also influence pricing. A large contract does not necessarily reduce unit costs, through it can provide credits toward certain resources.

### Azure Marketplace

**Azure Marketplace** allows customers to find, try, buy, and provision applications and services from hundreds of leading services providers, all certified to run on Azure.

You can deploy third-party solutions such as firewall (e.g., Fortinet), antivirus tools, network appliances, backup services, and more.

When using a non-native (third-party) resource, any technical support needed must be handled by the **vendor/manufacturer**, not by Microsoft/Azure support.

### Calculating Total Cost on Azure

The **Azure Pricing Calculator** is a tool that helps estimate the cost of Azure products. Configurable options vary by product, but typically include:

- Region
- Tier
- Billing options
- Support options
- Programs and offers (e.g., agreements available to customers with large contracts)
- Azure Dev/Test pricing

#### Total Cost of Ownership (TCO) Calculator

The **TCO Calculator** estimates potential cost savings from migrating to Azure. It generates a report comparing on-premises infrastructure costs against the cost of running equivalent products and services on Azure.

#### Azure Management Costs

Azure Cost Management lets you track spending through a dashboard, review average monthly cloud costs, and identify active resources that are driving expenses up.

Setting up alerts is important to flag unusual spending events. The tool validates what is currently in use and generates cost forecasts for upcoming months based on recent usage and current-month spending.

With Azure Cost Management, you can:

- Generate billing reports
- Enrich billing data
- Define budgets
- Configure alerts for when costs exceed defined thresholds
- Review cost recommendations to optimize resource usage and maximize savings

### Tags

Tags are optional labels that are **not inherited automatically** by default. They provide:

- Metadata for Azure resources
- Logical organization for resources into a taxonomy
- Key-value (name-value) pairs
- Useful grouping for billing and cost allocation

You can create an **Azure Policy** to enforce tag requirements - preventing a resource creation unless all mandatory tags are provided. Through Azure Policy, you can also configure resources to inherit tags from their **Resource Group** or automatically apply a default tag name?value when none is specified.

## Governance & Compliance on Azure

### Blueprints, Policies, and Resource Locks

The user is responsible for maintaining the appropriate company service standards regarding access - determining what can be created and which users can create specific applications or resources.

It is also important to validate everything that is made available within the organization.

#### Azure Policy

**Azure Policy** helps to enforce organizational standards and assess compliance at scale, providing governance and resource consistency across regulatory compliance,cost, and management.

Policies let you create compliance standards across the organization. A policy is **not scoped to a specific user or person** - it defines a standard for the organization regardless of who is trying to create the resource. In this sense, **Azure Policy rules sit above user permissions**.

Policies can be assigned at:

- **Resource Group** level
- **Subscription** level (recommended/ideal scenario)

Key characteristics of Azure Policy:

- Evaluates and identifies Azure resources that are non-compliant the existing policies.
- Provides built-in policy definitions and initiatives across categories such as storage, networking, compute, security (Microsoft Defender for Cloud), and monitoring.

Policies have **conditions/states**: a policy can be created and kept **disabled (inactive)**, having no effect on the organization.

When a policy is **enabled (active)** and assigned to a subscription, resources can fall into the following states:

1. **Non-Compliant**: When someone attempts an action that violates a policy (e.g., creating a resource in an unauthorized geographic region), they are blocked or notified that the actions is non-compliant. Existing resources created **before** the policy was assigned are flagged as **non-compliant** rather than being automatically blocked or deleted.
2. **Remediation**: This determines whether existing non-compliant resources should be automatically corrected. For example, if a company struggles to identify cost centers across a subscription, it can enforce **Tags** on all new resources and apply a remediation task to add a default tag (e.g., *"Validate Tag"* or *"Validate Cost Center"*) to existing resources missing one. During **remediation**, existing non-compliant resources are evaluated and **modified** to reach compliance. Some built-in Azure Policy definitions support remediation tasks, while others do not.
3. **Compliant**: All resources that meet the specific policy requirements and follow the expected standards.

Policy definitions cover multiple categories, with **standardization** as the central concept. Always keep in mind that Azure Policy focuses on **resource management and standardization**, not on individual permissions.

### Managing Resource Locks

#### Resource Lock

Key characteristics of **Resource Lock**:

1. Protect Azure resources from accidental deletion or modification.
2. Managed at the **Subscription**, **Resource Group**, or **individual resource** level in the Azure Portal.

The main goal is to preserve the state of a resource and prevent deletion - both **intentional and unintentional**

When a delete lock is applied to a resource group (or any other scope), even a user with full permissions cannot delete the resource unless they also have permission to remove the lock first.

While locks prevent accidents, they can also introduce operational issues. For example, if a delete lock is placed on a resource group used by a backup job that spins up temporary virtual machines, the backup task will fail to delete those VMs after finishing because of the lock. Always evaluate the context, workflows, and potential impacts before applying a lock.

Unlike **Tags** (which are not inherited automatically), **Resource Locks are inherited top-down**: applying a lock at a parent scope (e.g., Resource Group) automatically applies it to all child resources inside it.

| Lock Type        | Read | Update | Delete |
|------------------|------|--------|--------|
| **CanNotDelete** | Yes  | Yes    | No     |
| **ReadOnly**     | Yes  | No     | No     |

When the resource is moved from a resource group to another, its lock is **not transferred** with it.

#### Service Trust Portal

Through the **Service Trust Portal** you can see which strategies Microsoft follows regarding data protection, AI content evaluation, and the protocols and laws governing customer information across different countries and legal frameworks.

The portal also documents how Microsoft meets regulatory standards for specific industries - such as banking, pharmaceuticals, and government sectors.

#### Microsoft Purview

**Microsoft Purview** is a family of data governance, risk, and compliance solutions that provides a unified view of your data across **on-premises**, **multi-cloud**, and **Software as a Service(SaaS)** environments.

When evaluating a database, for example, Microsoft Purview provides detailed visibility down to tables, columns, and rows, as well as who can modify the data.

Main features:

- **Automated data discovery**
- **Sensitive data classification:** Allows users to label and defined confidentiality levels.
- **End-to-End data lineage:** Tracks the complete data lifecycle and traceability.

## Management and Deployment Tools on Azure

### Tools to Interact with Azure

To interact with Azure, the following tools are available:

- Azure Portal
- Azure Cloud Shell
- Azure PowerShell
- Azure CLI

#### Azure Arc

**Azure Arc** is available in the Azure Portal regardless of the subscription model.

It is a multicloud management tool designed to manage resources that live **outside** of Azure - making it especially useful in scenarios where an organization has both an Azure subscription and an **on-premises** environment, which would otherwise require managing two separate platforms.

To onboard on-premises servers, you run an agent script on those machines. Once registered, they appear in the Azure Arc module inside the Azure Portal and can be managed directly from the cloud.

This same approach extends to other cloud providers, such as **Amazon Web Services (AWS)** and **Google Cloud Platform (GCP)**.

**Key point:** Azure Arc is not intended to manage virtual machines or resources that are already running inside Azure - its purpose is to govern and manage what is **outside** Azure.

#### Azure Resource Manager (ARM)

**Azure Resource Manager (ARM)** is the deployment and management layer for Azure that enables you to create, update, and delete resources in your subscription.

It receives management request, validates and translates them into a consistent format that Azure understands, and executes the requested operations - whether creating, updating, or deleting resources.

#### Infrastructure as Code (IaC)

**Infrastructure as Code (IaC)** has become an essential practice for modern cloud environments.

Key characteristic of IaC include:

- **Consistency:** Ensures consistent deployments across the entire cloud ecosystem.
- **Scale:** Enables configuration management at scale.
- **Speed:** Quickly provisions additional environments using standardized configurations and build.

#### ARM Templates

**ARM Templates** are JSON files used to define and deploy Azure infrastructure declaratively without writing imperative programming commands.

Key features and benefits of ARM Templates:

- **Declarative syntax:** You define *what* you want to deploy without scripting the steps of *how* to create it.
- **Repeatable results (Idempotency):** Deploying the same template multiple times produces the same consistent environment state (be careful with globally unique resource names when deploying new instance).
- **Orchestration:** ARM automatically determines the right order toi deploy interdependent resources.
- **Modular files:** Templates can be split into smaller, reusable linked files.
- **Built-in validation:** Templates are validated before deployment to catch errors early instead of failing mid-deployment.
- **Exportable code:** Existing deployments can be exported as templates to maximize reuse.

##### Azure Bicep

**Azure Bicep** is a domain-specific language (DSL) that uses declarative syntax to deploy and automate Azure resources more cleanly than raw JSON ARM templates.

It is a native Microsoft language compatible **only  with Microsoft Azure**.

```bicep
param location string = resourceGroup().location
param storageAccountName string = 'toylaunch${uniqueString(resourceGroup().id)}'

resource storageAccount 'Microsoft.Storage/storageAccounts@2021-06-01' = {
    name: storageAccountName
    location: location
    sku: {
        name: 'Standard_LRS'
    }
    kind: 'StorageV2'
    properties: {
        accessTier: 'Hot'
    }
}
```
