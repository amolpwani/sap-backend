using { com.ford.supplierquotationservice as my } from '../db/schema';

using { ZAPI_DMS_EXTRACT_SUPPLIER as external } from './external/ZAPI_DMS_EXTRACT_SUPPLIER';



service CatalogService  {
    entity QuotationHeader as projection on my.QuotationHeader;
   

    @readonly
    @cds.persistence.skip
   entity SupplierByContactExt as projection on external.ZCDSC_DMS_5_DIGIT_SUPPLIER;
}


