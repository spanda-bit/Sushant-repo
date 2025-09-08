/*
Auther: Harpreet Singh
Jira Tiket: EIA-3769
Description: It Updates CSF's Country Price on Visa Cost Matrix and PriceBookEntry record by matching on Country ISO code and Currency of Country Price.

*/
public with sharing class UpdatePriceOnVCMAndPBEOnCSFUpdateBatch implements Database.Batchable<sObject>, Database.Stateful {
    public List<Country_Specific_Fee__c> countrySpecificFeeList;
    public Map<Id,Country_Specific_Fee__c> csfIdCSFRecordMap;
    public Map<Id,Map<String,Decimal>> csfIdCurrencyCodeCountryPriceMap;
    public Map<String,Decimal> currencyCodeCountryPriceMap;
    public Set<String> currencyCodes = new Set<String>();
    public UpdatePriceOnVCMAndPBEOnCSFUpdateBatch(List<Country_Specific_Fee__c> listOfCSF) {
        this.countrySpecificFeeList = listOfCSF;
    }
    /*public Iterable<sObject> start(Database.BatchableContext bc) {
        system.debug('6 countrySpecificFeeList '+countrySpecificFeeList.size());
        return countrySpecificFeeList;
    }*/
    public Database.QueryLocator start(Database.BatchableContext bc) {
        List<String> productCodes = new List<String>{'VISA_RENEWAL','VISA_NEW_HIRE','VISA_DEPENDENT_RENEWAL','VISA_DEPENDENT'};
        Set<Id> csfIds = new Set<Id>();
        for(Country_Specific_Fee__c countrySpecificFee : countrySpecificFeeList){
            csfIds.add(countrySpecificFee.Id);
        }
        String query = 'Select Id,Name,Apply_these_prices_to_CPQ_1_0__c,Product__c,Product_Code__c,Country__r.Name,Country__r.ISO_2_Code__c,ISO_2_Code__c,Country__c from Country_Specific_Fee__c where Product_Code__c IN : productCodes and Id IN : csfIds';
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext bC, List<sObject> scope){        
        system.debug('14 listOfCSF '+scope);        
        if(scope.size() > 0){
            createCSFIdCSFMap(scope);
            //get Country Price related to CSFs
            csfIdCurrencyCodeCountryPriceMap = getCountryPrices(scope);
            system.debug('updateVisaCostMatrix');
            //update Visa Cost Matrix records (matching on Country ISO code and Currency of Country Price)
            updateVisaCostMatrix(scope);
            system.debug('updatePriceBookEntries');
            //update Price Book Entry records (matching on Country ISO code and Currency of Country Price)
            updatePriceBookEntries(scope);
        }
    }    
    public void finish(Database.BatchableContext bc) {
        List<Country_Specific_Fee__c> countrySpecificFeeListToUpdate = new List<Country_Specific_Fee__c>();
        for(Country_Specific_Fee__c  countrySpecificFee : csfIdCSFRecordMap.values()){
            countrySpecificFee.Apply_these_prices_to_CPQ_1_0__c = false;
            countrySpecificFeeListToUpdate.add(countrySpecificFee);
        }
        UPDATE countrySpecificFeeListToUpdate;
    }
    private void createCSFIdCSFMap(List<Country_Specific_Fee__c> listOfCSF){
        csfIdCSFRecordMap = new Map<Id,Country_Specific_Fee__c>();
        for(Country_Specific_Fee__c countrySpecificFee : listOfCSF){
            csfIdCSFRecordMap.put(countrySpecificFee.Id,countrySpecificFee);
        }
    }
    //get Country Price related to CSF
    private Map<Id,Map<String,Decimal>> getCountryPrices(List<Country_Specific_Fee__c> listOfCSF){
        Map<Id,Map<String,Decimal>> csfIdCurrencyCodeCountryPriceMap = new Map<Id,Map<String,Decimal>>();
        currencyCodeCountryPriceMap = new Map<String,Decimal>();
        List<Country_Price__c> countryPriceList = [SELECT Id,Name,CurrencyIsoCode,List_Price__c,Country_Specific_Fee__c FROM Country_Price__c WHERE Country_Specific_Fee__c IN : listOfCSF ORDER BY CurrencyIsoCode ASC];
        if(countryPriceList.size() > 0){
            for(Country_Price__c countryPrice : countryPriceList){
                currencyCodes.add(countryPrice.CurrencyIsoCode);
                if(csfIdCurrencyCodeCountryPriceMap.containsKey(countryPrice.Country_Specific_Fee__c)){
                    currencyCodeCountryPriceMap = csfIdCurrencyCodeCountryPriceMap.get(countryPrice.Country_Specific_Fee__c);
                    currencyCodeCountryPriceMap.put(countryPrice.CurrencyIsoCode,countryPrice.List_Price__c);
                    csfIdCurrencyCodeCountryPriceMap.put(countryPrice.Country_Specific_Fee__c,currencyCodeCountryPriceMap);
                }
                else{
                    currencyCodeCountryPriceMap = new Map<String,Decimal>();
                    currencyCodeCountryPriceMap.put(countryPrice.CurrencyIsoCode,countryPrice.List_Price__c);
                    csfIdCurrencyCodeCountryPriceMap.put(countryPrice.Country_Specific_Fee__c,currencyCodeCountryPriceMap);
                }
            }
        }
        return csfIdCurrencyCodeCountryPriceMap;
    }
    //update Visa Cost Matrix records
    private void updateVisaCostMatrix(List<Country_Specific_Fee__c> listOfCSF){
        system.debug('csfIdCurrencyCodeCountryPriceMap '+csfIdCurrencyCodeCountryPriceMap);
        Set<String> countries = new Set<String>();
        //Set<Id> countries = new Set<Id>();
        Map<String,Id> countryProductIdCSFIdMap = new Map<String,Id>();
        Set<String> productIds = new Set<String>();
        for(Country_Specific_Fee__c countrySpecificFee : listOfCSF){
            countries.add(countrySpecificFee.Country__c);
            productIds.add(countrySpecificFee.Product__c);
            countryProductIdCSFIdMap.put(String.ValueOF(countrySpecificFee.Country__c)+countrySpecificFee.Product__c,countrySpecificFee.Id);
        }
        system.debug('countries '+countries);
        system.debug('countryProductIdCSFIdMap '+countryProductIdCSFIdMap);
        //get Visa Cost Matrix records
        List<Visa_pricing_matrix__c> visaPriceMatrixList = [SELECT Id,Name,CurrencyIsoCode,LastModifiedDate,Price__c,Product__c,Country__c, Parent_Country__c FROM Visa_pricing_matrix__c WHERE CurrencyIsoCode IN : currencyCodes AND Product__c IN : productIds AND Parent_Country__c IN : countries];
        system.debug('visaPriceMatrixList '+visaPriceMatrixList);
        if(visaPriceMatrixList.size() > 0){
            for(Visa_pricing_matrix__c visaPriceMatrix : visaPriceMatrixList){
                if(currencyCodeCountryPriceMap.containsKey(visaPriceMatrix.CurrencyIsoCode) && currencyCodeCountryPriceMap.get(visaPriceMatrix.CurrencyIsoCode) != null){
                    //visaPriceMatrix.Price__c = currencyCodeCountryPriceMap.get(visaPriceMatrix.CurrencyIsoCode);
                    system.debug('visaPriceMatrix Price__c '+csfIdCurrencyCodeCountryPriceMap.get(countryProductIdCSFIdMap.get(String.ValueOF(visaPriceMatrix.Parent_Country__c)+visaPriceMatrix.Product__c)));
                    visaPriceMatrix.Price__c = getPrice(countryProductIdCSFIdMap.get(String.ValueOF(visaPriceMatrix.Parent_Country__c)+visaPriceMatrix.Product__c),visaPriceMatrix.CurrencyIsoCode);
                }
            }
            system.debug('updated visaPriceMatrixList '+visaPriceMatrixList);
            UPDATE visaPriceMatrixList;
        }
    }
    //update PriceBookEntries records
    private void updatePriceBookEntries(List<Country_Specific_Fee__c> listOfCSF){
        List<PriceBookEntry> priceBookEntryList = getPriceBookEntries(listOfCSF);//get PriceBookEntries records
        Map<String,Set<Id>> countryISOCodeProductIdCSFIdMap = getCountryISOCodeProductIdCSFIdMap(listOfCSF);
        system.debug('countryISOCodeProductIdCSFIdMap '+countryISOCodeProductIdCSFIdMap);
        if(priceBookEntryList.size() > 0){
            system.debug('priceBookEntryList '+priceBookEntryList);
            for(PriceBookEntry priceBookEntryRecord : priceBookEntryList){
                //if(countryISOCodeProductIdCSFIdMap.containsKey(priceBookEntryRecord.Product2.ISO_2_Code__c) && countryISOCodeProductIdCSFIdMap.get(priceBookEntryRecord.Product2.ISO_2_Code__c) != null){
                    system.debug('csfIds '+countryISOCodeProductIdCSFIdMap.get(priceBookEntryRecord.Product2.ISO_2_Code__c));
                    for(Id csfId : countryISOCodeProductIdCSFIdMap.get(priceBookEntryRecord.Product2.ISO_2_Code__c)){
                        Country_Specific_Fee__c countrySpecificFee = getCSF(csfId);//get CSF record
                        system.debug('countrySpecificFee '+countrySpecificFee);
                        if(countrySpecificFee != null){
                            updatePriceBookEntry(priceBookEntryRecord,countrySpecificFee);
                            system.debug('priceBookEntryRecord '+priceBookEntryRecord);
                        }
                    }
                //}
            }
            system.debug('priceBookEntryList '+priceBookEntryList);
            UPDATE priceBookEntryList;
        }
    }
    //get PriceBookEntries records
    private Map<String,Set<Id>> getCountryISOCodeProductIdCSFIdMap(List<Country_Specific_Fee__c> listOfCSF){
        Map<String,Set<Id>> countryISOCodeProductIdCSFIdMap = new Map<String,Set<Id>>();
        for(Country_Specific_Fee__c countrySpecificFee : listOfCSF){
            if(countryISOCodeProductIdCSFIdMap.containsKey(countrySpecificFee.Country__r.ISO_2_Code__c)){
                Set<Id> csfIds = countryISOCodeProductIdCSFIdMap.get(countrySpecificFee.Country__r.ISO_2_Code__c);
                csfIds.add(countrySpecificFee.Id);
                countryISOCodeProductIdCSFIdMap.put(countrySpecificFee.Country__r.ISO_2_Code__c,csfIds);
            }
            else{
                countryISOCodeProductIdCSFIdMap.put(countrySpecificFee.Country__r.ISO_2_Code__c,new Set<Id>{countrySpecificFee.Id});
            }
        }
        return countryISOCodeProductIdCSFIdMap;
    }
    //get PriceBookEntries records
    private List<PriceBookEntry> getPriceBookEntries(List<Country_Specific_Fee__c> listOfCSF){
        Set<String> iso2Codes = new Set<String>();
        for(Country_Specific_Fee__c countrySpecificFee : listOfCSF){
            iso2Codes.add(countrySpecificFee.Country__r.ISO_2_Code__c);
        }
        system.debug('iso2Codes '+iso2Codes);
        List<PriceBookEntry> priceBookEntryList = [select Id,Name,CurrencyIsoCode,Product2.ISO_2_Code__c,Product2Id,LastModifiedDate,Visa_Fee_per_Prof_including_G_L_Fees__c,Visa_Fee_Ren_per_Prof_incl_G_L_Fees__c,Visa_Fee_for_Spouse_Dependents__c,Visa_Renwl_Fee_for_Spouse_Dependents__c from PriceBookEntry where CurrencyIsoCode IN :currencyCodes and Product2.ISO_2_Code__c IN : iso2Codes order by CurrencyIsoCode];
        return priceBookEntryList;
    }
    
    //get price to update
    private Decimal getPrice(Id csfId,String currencyCode){
        Decimal price;
        if(csfIdCurrencyCodeCountryPriceMap.containsKey(csfId) && csfIdCurrencyCodeCountryPriceMap.get(csfId) != null){
            if(csfIdCurrencyCodeCountryPriceMap.get(csfId).containsKey(currencyCode) && csfIdCurrencyCodeCountryPriceMap.get(csfId).get(currencyCode) != null){
                price = csfIdCurrencyCodeCountryPriceMap.get(csfId).get(currencyCode);
            }
        }
        return price;
    }
    //get country Specific Fee record
    private Country_Specific_Fee__c getCSF(Id csfId){
        Country_Specific_Fee__c countrySpecificFee;
        if(csfIdCSFRecordMap.containsKey(csfId) && csfIdCSFRecordMap.get(csfId) != null){
            countrySpecificFee = csfIdCSFRecordMap.get(csfId);
        }
        return countrySpecificFee;
    }
    //update PBE record field as per product code
    private void updatePriceBookEntry(PriceBookEntry priceBookEntryRecord, Country_Specific_Fee__c countrySpecificFee){
        if(countrySpecificFee.Product_Code__c == 'VISA_RENEWAL'){
            priceBookEntryRecord.Visa_Fee_Ren_per_Prof_incl_G_L_Fees__c = getPrice(countrySpecificFee.Id,priceBookEntryRecord.CurrencyIsoCode);
        }
        else if(countrySpecificFee.Product_Code__c == 'VISA_NEW_HIRE'){
            priceBookEntryRecord.Visa_Fee_per_Prof_including_G_L_Fees__c = getPrice(countrySpecificFee.Id,priceBookEntryRecord.CurrencyIsoCode);
        }
        else if(countrySpecificFee.Product_Code__c == 'VISA_DEPENDENT_RENEWAL'){
            priceBookEntryRecord.Visa_Renwl_Fee_for_Spouse_Dependents__c = getPrice(countrySpecificFee.Id,priceBookEntryRecord.CurrencyIsoCode);
        }
        else if(countrySpecificFee.Product_Code__c == 'VISA_DEPENDENT'){
            priceBookEntryRecord.Visa_Fee_for_Spouse_Dependents__c = getPrice(countrySpecificFee.Id,priceBookEntryRecord.CurrencyIsoCode);
        }        
    }
}