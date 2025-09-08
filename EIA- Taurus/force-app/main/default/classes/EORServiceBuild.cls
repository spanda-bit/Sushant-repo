public class EORServiceBuild {
    
    String countryAttribute;
    String pricingModel;
    Id quoteId;
    
    public EORServiceBuild(String countryAttribute, String pricingModel, Id quoteId){
        this.countryAttribute = countryAttribute;
        this.pricingModel = pricingModel;
        this.quoteId = quoteId;
    }
                
    public void getAttributes(){        
        QuoteReader reader = new QuoteReader();
        QuoteModel quote = reader.read(quoteId);
        
        ConfigLoader loader = new ConfigLoader();
        ProductModel product = loader.load('01t6T0000073YjaQAE', quote, null);
        
        List<ProductModel> productModels = new List<ProductModel>();
        productModels.add(product);
        ProductAdder adder = new ProductAdder();
        quote = adder.add(quote, productModels, 0);
        
        QuoteSaver saver = new QuoteSaver();
        quote = saver.save(quote);
                
        SBQQ__QuoteLine__c eorQL = createQuoteLine('01u6T00000IW9eUQAT',null,null,'01t6T0000073Yj4QAE');
        insert eorQL;
        
        List<Country_Specific_Fee__c> csfs = [SELECT Id, Product__c, Product__r.Name, Country__c FROM Country_Specific_Fee__c 
                                              WHERE Payroll_Note__c = false AND ISO_2_Code__c = :this.countryAttribute AND GP_Meridian_Core__c = true
                                             AND GP_Include__c = true AND GP_Meridian_Prime__c = true AND Is_Active__c = true];
                        
        Set<Id> productIds = new Set<Id>();
        for(Country_Specific_Fee__c csf : csfs){
            productIds.add(csf.Product__c);
        }
        productIds.add('01t6T0000073YjFQAU'); //profQL
        productIds.add('01t6T0000073Yj7QAE'); //mcfQL
        
        Map<Id,SBQQ__ProductOption__c> poMap = new Map<Id,SBQQ__ProductOption__c>();
        for(SBQQ__ProductOption__c po : [SELECT Id, SBQQ__ConfiguredSKU__c, SBQQ__OptionalSKU__c, SBQQ__Feature__c FROM SBQQ__ProductOption__c WHERE SBQQ__OptionalSKU__c IN :productIds]){
            poMap.put(po.SBQQ__OptionalSKU__c,po);
        }
        
        SBQQ__QuoteLine__c profQL = createQuoteLine('01u6T00000IW9exQAD','a5HTH000000cgRk2AI',eorQL.Id,'01t6T0000073YjFQAU');
        insert profQL;
        
        SBQQ__QuoteLine__c mcfQL = createQuoteLine('01u6T00000IW9eXQAT','a5HTH000000cgRT2AY',profQL.Id,'01t6T0000073Yj7QAE');
        insert mcfQL;

        Map<Id,PricebookEntry> productPBMap = new Map<Id,PricebookEntry>();
        for(PricebookEntry pb : [SELECT Id, Product2Id FROM PricebookEntry WHERE Product2Id IN :productIds AND Pricebook2.Name = 'Universal Price Book' AND CurrencyIsoCode = 'USD']){
            productPBMap.put(pb.Product2Id,pb);
        }
        
        List<SBQQ__QuoteLine__c> quoteLines = new List<SBQQ__QuoteLine__c>();
        for(Country_Specific_Fee__c csf : csfs){
            if(productPBMap.get(csf.Product__c) != null){
                Id pId = csf.Product__c;
                Id pbeId = productPBMap.get(pId)?.Id;
                Id poId = poMap.get(pId).Id;
                Id reqById = poMap.get(pId).SBQQ__ConfiguredSKU__c == '01t6T0000073Yj4QAE' ? eorQL.Id : profQL.Id;
                //String dynamicOptionId = poMap.get(pId).SBQQ__Feature__c+':'+pId;
                SBQQ__QuoteLine__c ql = createQuoteLine(pbeId,poId,reqById,pId);
                quoteLines.add(ql);
            }
        }
        if(!quoteLines.isEmpty()){
            insert quoteLines;
        }
    }
    
    public SBQQ__QuoteLine__c createQuoteLine(Id pbeId, Id optionId, Id reqById, Id productId){
		SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.SBQQ__Quote__c = this.quoteId;
        ql.GP_Country_Attribute__c = this.countryAttribute;
        ql.ProductPriceModel__c = this.pricingModel;
        ql.SBQQ__PricebookEntryId__c = pbeId;
        ql.SBQQ__Product__c = productId;
        ql.SBQQ__ProductOption__c = optionId;
        ql.SBQQ__RequiredBy__c = reqById;        
		ql.SBQQ__Quantity__c = 12;
        ql.Base__c = 1000;
        ql.Variable__c = 0;        
        return ql;
    }

}