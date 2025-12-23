using {CatalogService} from './cat-service';

// Dropdown Annotations for UI
annotate CatalogService.QuotationHeader with {
    MfgSiteCode       @Common.ValueListWithFixedValues: true
                      @Common.ValueList : {
        CollectionPath : 'SupplierByContactExt',
        Parameters     : [
            { $Type : 'Common.ValueListParameterInOut', LocalDataProperty : MfgSiteCode, ValueListProperty : 'Supplier5' },
            { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'FullName' }
        ]
    };
    ProtoTypeSiteCode @Common.ValueListWithFixedValues: true
                      @Common.ValueList : {
        CollectionPath : 'SupplierByContactExt',
        Parameters     : [
            { $Type : 'Common.ValueListParameterInOut', LocalDataProperty : ProtoTypeSiteCode, ValueListProperty : 'Supplier5' },
            { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'FullName' }
        ]
    };
    ShipFromSiteCode  @Common.ValueListWithFixedValues: true
                      @Common.ValueList : {
        CollectionPath : 'SupplierByContactExt',
        Parameters     : [
            { $Type : 'Common.ValueListParameterInOut', LocalDataProperty : ShipFromSiteCode, ValueListProperty : 'Supplier5' },
            { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'FullName' }
        ]
    };
}
// 2. UI Layout for Quotation Header
annotate CatalogService.QuotationHeader with @(UI: {
    HeaderInfo        : {
        TypeName      : 'Quotation Header',
        TypeNamePlural: 'Quotation Headers',
        Title         : {Value: ID},
        Description   : {Value: Supplier}
    },
    // Filters set to Supplier ID and Purchasing Org
    SelectionFields   : [
        Supplier,
        PurchaseOrg
    ],
    // Line Item columns as per your request: Quotation ID, UUID, ID, Supplier
    LineItem          : [
       
        {
            $Type : 'UI.DataField',
            Value : ID,
            Label : 'ID'
        },
        {
            $Type : 'UI.DataField',
            Value : SqmQuotationId,
            Label : 'SqmQuotation ID'
        },
        {
            $Type : 'UI.DataField',
            Value : Supplier,
            Label : 'Supplier'
        },
        {
            $Type : 'UI.DataField',
            Value : PurchaseOrg,
            Label : 'Purchasing Org'
        }
    ],
    Facets            : [{
        $Type : 'UI.CollectionFacet',
        Label : 'Quotation Details',
        Facets: [{
            $Type : 'UI.ReferenceFacet',
            Target: '@UI.FieldGroup#MainQuotation',
            Label : 'General Information'
        }]
    }],
    FieldGroup #MainQuotation: {Data: [
        {
            Value                  : ID,
            ![@Common.FieldControl]: #ReadOnly,
            Label                  : 'UUID'
        },
        {
            Value                  : SqmQuotationId,
            ![@Common.FieldControl]: #ReadOnly,
            Label                  : 'SqmQuotation ID'
        },
        {
            Value                  : Supplier,
            ![@Common.FieldControl]: #ReadOnly,
            Label                  : 'Supplier'
        },
        {
            Value                  : PurchaseOrg,
            ![@Common.FieldControl]: #ReadOnly,
             Label                  : 'Purchasing Org'
        },
        {Value: MfgSiteCode},       // Editable Dropdown
        {Value: ProtoTypeSiteCode}, // Editable Dropdown
        {Value: ShipFromSiteCode}   // Editable Dropdown
    ]}
}) {
    ID                @title: 'ID';
    SqmQuotationId     @title: 'SqmQuotation ID';
    Supplier        @title: 'Supplier';
    PurchaseOrg     @title: 'Purchasing Org';
    MfgSiteCode       @title: 'Manufacturing Site Code';
    ProtoTypeSiteCode @title: 'Proto Type';
    ShipFromSiteCode  @title: 'Ship From';
};