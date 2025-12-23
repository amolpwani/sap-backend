# SAP CAP Java Backend - Quotation Management Service

SAP Cloud Application Programming (CAP) model backend service for supplier quotation management, built with Spring Boot and Java.

## Overview

This is a SAP CAP Java backend service that provides OData V4 APIs for managing supplier quotations. It includes integration with external SAP S/4HANA services for supplier data.

## Features

- **OData V4 Service**: RESTful API with full CRUD operations
- **QuotationHeader Entity**: Manage quotation headers with custom site codes
- **Supplier Integration**: Optional integration with SAP S/4HANA supplier service
- **H2 In-Memory Database**: Built-in database for local development
- **CDS Annotations**: UI annotations for Fiori Elements rendering
- **Spring Boot**: Enterprise-grade Java framework

## Prerequisites

### Local Development
- **Java**: JDK 17 or higher
- **Maven**: v3.8.x or higher
- **Node.js**: v18.x or higher (for CDS tools)
- **Git**: For version control

### SAP Business Application Studio (BAS)
- SAP Business Application Studio subscription
- Dev Space with "SAP Cloud Business Application" extensions enabled
- Java 17 runtime

## Installation

### 1. Clone the Repository

```bash
git clone https://github.com/amolpwani/sap-backend.git
cd sap-backend/ierp-dms-custom-quotation-btp-main
```

### 2. Install Dependencies

```bash
# Install Node.js dependencies (for CDS tools)
npm install

# Maven dependencies will be downloaded automatically during build
```

## Running the Application

### Local Development

1. **Build and Run with Maven**

```bash
mvn clean install
mvn spring-boot:run
```

Or run directly from the root:

```bash
cd ierp-dms-custom-quotation-btp-main
mvn spring-boot:run
```

2. **Access the Service**
   - **Service Root**: `http://localhost:8080/catalog/`
   - **Metadata**: `http://localhost:8080/catalog/$metadata`
   - **QuotationHeader**: `http://localhost:8080/catalog/QuotationHeader`

3. **H2 Console** (Optional)
   - URL: `http://localhost:8080/h2-console`
   - JDBC URL: `jdbc:h2:mem:testdb`
   - Username: `sa`
   - Password: (leave empty)

### SAP Business Application Studio (BAS)

1. **Open the Project in BAS**
   - Create a Dev Space with "SAP Cloud Business Application" extensions
   - Clone the repository in BAS terminal
   - Open the project folder

2. **Install Dependencies**

```bash
npm install
```

3. **Build the Project**

```bash
mvn clean install
```

4. **Run the Application**

```bash
mvn spring-boot:run
```

5. **Access the Service**
   - BAS will provide a service URL
   - Append `/catalog/` to access the OData service

### Using CDS Watch (Alternative)

For development with auto-reload:

```bash
cds watch
```

This will start the service with hot-reload capabilities.

## Project Structure

```
ierp-dms-custom-quotation-btp-main/
├── db/
│   ├── data/                       # Sample data CSV files
│   └── schema.cds                  # Database schema definitions
├── srv/
│   ├── external/
│   │   ├── ZAPI_DMS_EXTRACT_SUPPLIER.edmx  # External service metadata
│   │   └── ZAPI_DMS_EXTRACT_SUPPLIER.csn   # External service CSN
│   ├── src/main/
│   │   ├── java/com/ford/handler/
│   │   │   ├── Application.java            # Spring Boot main class
│   │   │   └── CatalogServiceHandler.java  # Service handler
│   │   └── resources/
│   │       ├── application.yaml            # Spring Boot configuration
│   │       ├── schema-h2.sql              # H2 database schema
│   │       └── edmx/csn.json              # Service metadata
│   ├── annotation.cds              # UI annotations
│   ├── cat-service.cds             # Service definitions
│   └── pom.xml                     # Maven configuration (service module)
├── pom.xml                         # Maven configuration (root)
├── package.json                    # Node.js dependencies
└── README.md
```

## Configuration

### application.yaml

Key configuration in `srv/src/main/resources/application.yaml`:

```yaml
cds:
  security:
    authentication:
      enabled: false              # Disable auth for local dev
    mock:
      enabled: true               # Use mock authentication
  remote:
    services:
      '[ZAPI_DMS_EXTRACT_SUPPLIER]':
        destination:
          name: ZAPI_DMS_EXTRACT_SUPPLIER
        type: odata-v4
```

**For Local Development**: Remote service is optional. The handler will return empty results if not available.

### Database Configuration

**H2 In-Memory Database** (Default for local):
- Automatically configured
- Data is lost on restart
- Schema defined in `schema-h2.sql`

**PostgreSQL** (For production):
- Update `application.yaml` with PostgreSQL connection details
- Deploy schema using CDS deployment tools

## API Endpoints

### OData V4 Service

**Base URL**: `http://localhost:8080/catalog/`

#### QuotationHeader Entity

- **GET** `/QuotationHeader` - List all quotations
- **GET** `/QuotationHeader('{id}')` - Get single quotation
- **POST** `/QuotationHeader` - Create new quotation
- **PATCH** `/QuotationHeader('{id}')` - Update quotation
- **DELETE** `/QuotationHeader('{id}')` - Delete quotation

#### Example Requests

**Get All Quotations**:
```bash
curl http://localhost:8080/catalog/QuotationHeader
```

**Get Single Quotation**:
```bash
curl http://localhost:8080/catalog/QuotationHeader('Q001')
```

**Create Quotation**:
```bash
curl -X POST http://localhost:8080/catalog/QuotationHeader \
  -H "Content-Type: application/json" \
  -d '{
    "QuotationId": "Q001",
    "SupplierCode": "SUP001",
    "MfgSiteCode": "MFG01",
    "ProtoTypeSiteCode": "PROTO01",
    "ShipFromSiteCode": "SHIP01"
  }'
```

**Update Quotation**:
```bash
curl -X PATCH http://localhost:8080/catalog/QuotationHeader('Q001') \
  -H "Content-Type: application/json" \
  -d '{
    "MfgSiteCode": "MFG02"
  }'
```

### Batch Requests

OData V4 supports batch processing:

```bash
curl -X POST http://localhost:8080/catalog/$batch \
  -H "Content-Type: multipart/mixed; boundary=batch_123" \
  --data-binary @batch-request.txt
```

## Data Model

### QuotationHeader Entity

```cds
entity QuotationHeader {
  key QuotationId       : String(10);
      SupplierCode      : String(10);
      SupplierName      : String(100);
      QuotationDate     : Date;
      ValidFrom         : Date;
      ValidTo           : Date;
      Status            : String(20);
      MfgSiteCode       : String(10);
      ProtoTypeSiteCode : String(10);
      ShipFromSiteCode  : String(10);
      CreatedAt         : Timestamp;
      CreatedBy         : String(50);
      ModifiedAt        : Timestamp;
      ModifiedBy        : String(50);
}
```

## External Service Integration

### ZAPI_DMS_EXTRACT_SUPPLIER

Optional integration with SAP S/4HANA supplier service for dropdown value help.

**Configuration**:
1. Set up destination in SAP BTP Cockpit
2. Name: `ZAPI_DMS_EXTRACT_SUPPLIER`
3. Type: HTTP
4. URL: Your S/4HANA system URL
5. Authentication: BasicAuthentication or OAuth2

**Handler**: `CatalogServiceHandler.java`
- Automatically handles requests to `SupplierByContactExt`
- Falls back to empty results if service unavailable (local dev)

## Building for Production

### Build JAR

```bash
mvn clean package
```

Output: `srv/target/ierp-dms-custom-quotation-srv-exec.jar`

### Run JAR

```bash
java -jar srv/target/ierp-dms-custom-quotation-srv-exec.jar
```

## Deployment

### Deploy to SAP BTP Cloud Foundry

1. **Build the application**
   ```bash
   mvn clean package
   ```

2. **Create manifest.yml**
   ```yaml
   applications:
   - name: quotation-service
     path: srv/target/ierp-dms-custom-quotation-srv-exec.jar
     memory: 1G
     buildpack: sap_java_buildpack
     env:
       JBP_CONFIG_COMPONENTS: "jres: ['com.sap.xs.java.buildpack.jre.SAPMachineJRE']"
       JBP_CONFIG_SAP_MACHINE_JRE: '{ version: 17.+ }'
   ```

3. **Deploy**
   ```bash
   cf push
   ```

### Deploy to SAP BTP Kyma

Use the provided `mta.yaml` for MTA-based deployment.

```bash
mbt build
cf deploy mta_archives/ierp-dms-custom-quotation-btp_1.0.0.mtar
```

## Testing

### Unit Tests

```bash
mvn test
```

### Integration Tests

```bash
mvn verify
```

### Manual Testing with Postman

Import the OData metadata into Postman:
1. Create new request
2. Import from URL: `http://localhost:8080/catalog/$metadata`
3. Generate collection from OData

## Troubleshooting

### Port 8080 Already in Use

```bash
# Use different port
mvn spring-boot:run -Dspring-boot.run.arguments=--server.port=8081
```

### Destination Error (ZAPI_DMS_EXTRACT_SUPPLIER)

**Error**: `DestinationAccessException: Failed to get destination`

**Solution**: This is expected in local development. The handler is configured to return empty results when the remote service is unavailable.

To disable remote service completely, comment out in `application.yaml`:

```yaml
# cds:
#   remote:
#     services:
#       '[ZAPI_DMS_EXTRACT_SUPPLIER]':
#         destination:
#           name: ZAPI_DMS_EXTRACT_SUPPLIER
```

### Maven Build Fails

```bash
# Clean and rebuild
mvn clean install -U
```

### H2 Console Not Accessible

Ensure H2 console is enabled in `application.yaml`:

```yaml
spring:
  h2:
    console:
      enabled: true
```

## Environment Variables

- `SPRING_PROFILES_ACTIVE`: Set to `cloud` for cloud deployment
- `PORT`: Override default port (default: 8080)
- `JAVA_OPTS`: JVM options

## Technologies Used

- **SAP CAP Java**: v2.x
- **Spring Boot**: v3.x
- **Java**: 17
- **Maven**: 3.8+
- **H2 Database**: In-memory database
- **OData V4**: Data protocol

## Related Repositories

- **Frontend**: [https://github.com/amolpwani/sap-ui](https://github.com/amolpwani/sap-ui)

## License

Proprietary - Ford Motor Company

## Support

For issues or questions, please contact the development team.
