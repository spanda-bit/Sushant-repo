public class ComponentWrapper {
    @AuraEnabled public String id;
    @AuraEnabled public String name;
    @AuraEnabled public Decimal rate;
    @AuraEnabled public Decimal percentageOfAnnualIncome;
    @AuraEnabled public Decimal applicableIncome;
    @AuraEnabled public Decimal cost;
    @AuraEnabled public String note;
    @AuraEnabled public String componentId;

    public ComponentWrapper(Calculation_Component__c comp) {
        id = comp.Id;
        name = comp.Employer_Burden_Component__r.Name;
        rate = comp.Rate__c;
        percentageOfAnnualIncome = comp.of_Annual_Income__c;
        applicableIncome = comp.Applicable_Income__c;
        cost = comp.Cost__c;
        note = comp.Note__c;
        componentId = comp.Employer_Burden_Component__c;
    }
}