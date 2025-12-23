package com.ford.handler;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Component;

import com.sap.cds.services.cds.CdsReadEventContext;
import com.sap.cds.services.cds.CqnService;
import com.sap.cds.services.cds.RemoteService;
import com.sap.cds.services.handler.EventHandler;
import com.sap.cds.services.handler.annotations.On;
import com.sap.cds.services.handler.annotations.ServiceName;

@Component
@ServiceName("CatalogService")
public class CatalogServiceHandler implements EventHandler {

    @Autowired(required = false)
    @Qualifier("ZAPI_DMS_EXTRACT_SUPPLIER")
    private RemoteService s4HanaService;

    @On(event = CqnService.EVENT_READ, entity = "CatalogService.SupplierByContactExt")
    public void onReadSupplier(CdsReadEventContext context) {
        // Check if remote service is available
        if (s4HanaService != null) {
            context.setResult(s4HanaService.run(context.getCqn()));
        } else {
            // Return empty result for local development when remote service is not available
            context.setResult(java.util.Collections.emptyList());
        }
    }
}
