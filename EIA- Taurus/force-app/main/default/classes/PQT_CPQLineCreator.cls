public class PQT_CPQLineCreator {

    // Clase interna para devolver ambas listas de una vez
    public class LinesToInsert {
        public List<SBQQ__QuoteLine__c> parentLines;
        public List<SBQQ__QuoteLine__c> optionLines;
    }

    public LinesToInsert prepareLines(Id quoteId, Map<String, PQT_DataWrappers.OptionPropertiesWrapper> countryPayMap, Id eorServiceId, Id profId) {
        LinesToInsert result = new LinesToInsert();
        result.parentLines = new List<SBQQ__QuoteLine__c>();
        result.optionLines = new List<SBQQ__QuoteLine__c>();

        if (countryPayMap == null || countryPayMap.isEmpty()) {
            return result;
        }

        Map<String, SBQQ__QuoteLine__c> parentLinesByCountry = new Map<String, SBQQ__QuoteLine__c>();

        for (String countryCode : countryPayMap.keySet()) {
            SBQQ__QuoteLine__c mainBundleLine = new SBQQ__QuoteLine__c(
                SBQQ__Quote__c = quoteId,
                SBQQ__Product__c = eorServiceId,
                SBQQ__Quantity__c = 1,
                GP_Country_Attribute__c = countryCode
            );
            result.parentLines.add(mainBundleLine);
            parentLinesByCountry.put(countryCode, mainBundleLine);
        }

        // Insertamos las líneas de bundle para obtener sus IDs y poder enlazarlas
        if (!result.parentLines.isEmpty()) {
            insert result.parentLines;
        }

        for (String countryCode : countryPayMap.keySet()) {
            PQT_DataWrappers.OptionPropertiesWrapper countryData = countryPayMap.get(countryCode);
            SBQQ__QuoteLine__c parentLine = parentLinesByCountry.get(countryCode);

            if (parentLine.Id != null && countryData.payOfProfessionals != null) {
                for (PQT_DataWrappers.Pay professionalData : countryData.payOfProfessionals) {
                    SBQQ__QuoteLine__c optionLine = new SBQQ__QuoteLine__c(
                        SBQQ__Quote__c = quoteId,
                        SBQQ__Product__c = profId,
                        SBQQ__RequiredBy__c = parentLine.Id,
                        SBQQ__Quantity__c = professionalData.quantity,
                        Base__c = professionalData.basePay,
                        Variable__c = professionalData.variablePay
                    );
                    result.optionLines.add(optionLine);
                }
            }
        }
        
        return result;
    }
}