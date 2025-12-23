# SAP Business Application Studio (BAS) Setup Guide

Complete guide for setting up and running the Quotation Management Backend in SAP Business Application Studio.

## Prerequisites

1. **SAP BTP Account** with BAS subscription
2. **Dev Space** with the following extensions:
   - SAP Cloud Business Application
   - CDS Graphical Modeler
   - Java Tools
   - MTA Tools

## Step-by-Step Setup

### 1. Create Dev Space

1. Open SAP Business Application Studio
2. Click **Create Dev Space**
3. Name: `QuotationBackend`
4. Type: **SAP Cloud Business Application**
5. Select additional extensions:
   - ✅ CDS Graphical Modeler
   - ✅ Java Tools
   - ✅ MTA Tools
6. Click **Create Dev Space**
7. Wait for the dev space to start (Status: RUNNING)
8. Click the dev space name to open it

### 2. Clone the Repository

Open a new terminal in BAS (Terminal → New Terminal) and run:

```bash
# Clone the repository
git clone https://github.com/amolpwani/sap-backend.git

# Navigate to project directory
cd sap-backend/ierp-dms-custom-quotation-btp-main
```

### 3. Install Dependencies

```bash
# Install Node.js dependencies
npm install

# Maven dependencies will be downloaded during build
```

### 4. Verify Java Version

```bash
java -version
```

Expected output: Java 17 or higher

If Java 17 is not available, configure it:

```bash
# Set Java 17 as default
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export PATH=$JAVA_HOME/bin:$PATH
```

### 5. Build the Project

```bash
# Clean and build
mvn clean install
```

This will:
- Compile Java code
- Generate CDS artifacts
- Run tests
- Package the application

### 6. Run the Application

#### Option A: Using Maven (Recommended)

```bash
mvn spring-boot:run
```

#### Option B: Using CDS Watch

```bash
cds watch
```

This provides hot-reload during development.

### 7. Access the Service

Once started, you'll see output like:

```
Started Application in X.XXX seconds
```

**Service URLs** (BAS will provide the actual URLs):
- Service Root: `https://<workspace-id>-8080.apps.bas.sap.hana.ondemand.com/catalog/`
- Metadata: `https://<workspace-id>-8080.apps.bas.sap.hana.ondemand.com/catalog/$metadata`

**To get the exact URL**:
1. Click the **Ports** icon in the bottom panel
2. Find port **8080**
3. Click the **Open in Browser** icon
4. Append `/catalog/` to the URL

### 8. Test the Service

#### Using BAS Built-in REST Client

1. Create a new file: `test-requests.http`
2. Add test requests:

```http
### Get Metadata
GET https://<your-workspace>-8080.apps.bas.sap.hana.ondemand.com/catalog/$metadata

### Get All Quotations
GET https://<your-workspace>-8080.apps.bas.sap.hana.ondemand.com/catalog/QuotationHeader

### Create Quotation
POST https://<your-workspace>-8080.apps.bas.sap.hana.ondemand.com/catalog/QuotationHeader
Content-Type: application/json

{
  "QuotationId": "Q001",
  "SupplierCode": "SUP001",
  "MfgSiteCode": "MFG01",
  "ProtoTypeSiteCode": "PROTO01",
  "ShipFromSiteCode": "SHIP01"
}
```

3. Click **Send Request** above each request

#### Using curl in Terminal

```bash
# Get metadata
curl https://<your-workspace>-8080.apps.bas.sap.hana.ondemand.com/catalog/\$metadata

# Get all quotations
curl https://<your-workspace>-8080.apps.bas.sap.hana.ondemand.com/catalog/QuotationHeader
```

## Configuration for BAS

### Database Configuration

By default, the application uses H2 in-memory database. For persistent storage in BAS:

1. **Option 1: Use PostgreSQL Service**

Update `srv/src/main/resources/application.yaml`:

```yaml
spring:
  datasource:
    url: jdbc:postgresql://<db-host>:5432/quotation
    username: <username>
    password: <password>
  jpa:
    database-platform: org.hibernate.dialect.PostgreSQLDialect
```

2. **Option 2: Use SAP HANA Cloud**

Bind the application to HANA Cloud service instance.

### External Service Configuration

To enable the external supplier service in BAS:

1. **Create Destination in BAS**:
   - Open **Destinations** view
   - Create new destination: `ZAPI_DMS_EXTRACT_SUPPLIER`
   - Configure connection to S/4HANA system

2. **Verify Configuration**:

Check `srv/src/main/resources/application.yaml`:

```yaml
cds:
  remote:
    services:
      '[ZAPI_DMS_EXTRACT_SUPPLIER]':
        destination:
          name: ZAPI_DMS_EXTRACT_SUPPLIER
        type: odata-v4
```

## Running Frontend with Backend in BAS

### 1. Start Backend (This Project)

```bash
cd sap-backend/ierp-dms-custom-quotation-btp-main
mvn spring-boot:run
```

Note the backend URL (e.g., `https://<workspace>-8080.apps.bas.sap.hana.ondemand.com`)

### 2. Clone and Configure Frontend

Open a new terminal:

```bash
# Clone frontend
git clone https://github.com/amolpwani/sap-ui.git
cd sap-ui/ierp-dms-custom-quotation-ui-btp-Custom-fields

# Install dependencies
npm install
```

### 3. Update Frontend Configuration

Edit `ui5-local.yaml`:

```yaml
server:
  customMiddleware:
    - name: fiori-tools-proxy
      afterMiddleware: compression
      configuration:
        ignoreCertErrors: false
        backend:
          - path: /catalog
            url: https://<your-workspace>-8080.apps.bas.sap.hana.ondemand.com
```

Replace `<your-workspace>` with your actual BAS workspace ID.

### 4. Start Frontend

```bash
npm start
```

Access the UI via the provided BAS URL (port 3000).

## Debugging in BAS

### Enable Debug Mode

1. **Create Debug Configuration**:
   - Click **Run** → **Add Configuration**
   - Select **Java**
   - Choose **Spring Boot App**

2. **Set Breakpoints**:
   - Open `CatalogServiceHandler.java`
   - Click in the gutter to set breakpoints

3. **Start Debugging**:
   - Press **F5** or click **Run → Start Debugging**

### View Logs

```bash
# View application logs
tail -f logs/application.log

# Or check console output in the terminal
```

## Building MTA for Deployment

### 1. Build MTA Archive

```bash
# Build MTA
mbt build
```

This creates: `mta_archives/ierp-dms-custom-quotation-btp_1.0.0.mtar`

### 2. Deploy to Cloud Foundry

```bash
# Login to Cloud Foundry
cf login -a <api-endpoint>

# Deploy
cf deploy mta_archives/ierp-dms-custom-quotation-btp_1.0.0.mtar
```

### 3. Verify Deployment

```bash
# Check application status
cf apps

# View logs
cf logs quotation-service --recent
```

## Troubleshooting in BAS

### Issue: Port 8080 Already in Use

**Solution**:

```bash
# Find process using port 8080
lsof -i :8080

# Kill the process
kill -9 <PID>

# Or use different port
mvn spring-boot:run -Dspring-boot.run.arguments=--server.port=8081
```

### Issue: Maven Build Fails

**Solution**:

```bash
# Clear Maven cache
rm -rf ~/.m2/repository

# Rebuild
mvn clean install -U
```

### Issue: Out of Memory

**Solution**:

```bash
# Increase Maven memory
export MAVEN_OPTS="-Xmx1024m -XX:MaxPermSize=256m"

# Rebuild
mvn clean install
```

### Issue: Cannot Access Service URL

**Solution**:

1. Check if service is running:
   ```bash
   curl http://localhost:8080/catalog/
   ```

2. Verify port exposure in BAS:
   - Open **Ports** view
   - Ensure port 8080 is exposed
   - Click **Expose** if not visible

3. Check firewall/proxy settings in BAS workspace

### Issue: H2 Console Not Working

**Solution**:

H2 console may not work in BAS due to security restrictions. Use:
- REST API testing
- Database tools in BAS
- PostgreSQL service instead

## Best Practices for BAS

1. **Save Work Regularly**: BAS workspaces can timeout
2. **Use Git**: Commit changes frequently
3. **Monitor Resources**: Check memory/CPU usage
4. **Use Persistent Storage**: For production data
5. **Enable Auto-Save**: File → Preferences → Settings → Files: Auto Save

## Performance Tips

1. **Disable Unnecessary Extensions**: In dev space settings
2. **Use Maven Offline Mode**: After initial build
   ```bash
   mvn spring-boot:run -o
   ```
3. **Increase Dev Space Memory**: If available in your subscription
4. **Use CDS Watch**: For faster development cycles

## Additional Resources

- [SAP BAS Documentation](https://help.sap.com/docs/SAP%20Business%20Application%20Studio)
- [SAP CAP Java Documentation](https://cap.cloud.sap/docs/java/)
- [Spring Boot Documentation](https://docs.spring.io/spring-boot/docs/current/reference/html/)

## Support

For BAS-specific issues:
- Check SAP Community: https://community.sap.com
- Open support ticket in SAP BTP Cockpit
- Contact your SAP account team

For application issues:
- Check GitHub repository issues
- Contact development team
