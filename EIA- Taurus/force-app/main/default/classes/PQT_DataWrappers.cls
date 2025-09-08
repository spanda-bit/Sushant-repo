public class PQT_DataWrappers {
    
    public class Pay {
        @AuraEnabled public Decimal basePay;
        @AuraEnabled public Decimal variablePay;
        @AuraEnabled public Decimal quantity;
    }

    public class OptionPropertiesWrapper {
        @AuraEnabled public String countryCode;
        @AuraEnabled public List<Pay> payOfProfessionals;
    }

}