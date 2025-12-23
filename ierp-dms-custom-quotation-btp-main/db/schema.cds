using { managed, cuid } from '@sap/cds/common';

context com.ford.supplierquotationservice {
    entity QuotationHeader : cuid, managed {
        name  : String(100);
        MfgSiteCode       : String(10);
        ProtoTypeSiteCode : String(10);
        ShipFromSiteCode  : String(10);
        Supplier :String(10);
        SqmQuotationId:UUID;
        PurchaseOrg:String(4)
    }
}
