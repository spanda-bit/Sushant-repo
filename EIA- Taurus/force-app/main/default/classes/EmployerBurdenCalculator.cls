/**
* @File Name : EmployeeBurdenCalcOperations.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : May 9, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | May 9, 2025 |   | Initial Version
**/

public class EmployerBurdenCalculator {

    @AuraEnabled
    public static void calculateEmployerBurden(Id employerBurdenCalculationId) {
        // Convert to List form and call existing method
        calculateEmployerBurden(new List<Id>{employerBurdenCalculationId});
    }

    @InvocableMethod(label='Calculate Employer Burden' description='Calculates employer burden based on the Employer Burden Calculation record ID.' callout=false)
    public static void calculateEmployerBurden(List<Id> employerBurdenCalculationIds) {
        System.debug('code executed here');
        if (employerBurdenCalculationIds == null || employerBurdenCalculationIds.isEmpty()) {
            return;
        }

        Set<Id> ebcIds = new Set<Id>(employerBurdenCalculationIds);

        List<Employer_Burden_Calculation__c> ebcs;
        try {
            ebcs = [SELECT Id, Annual_Income__c, Country__c, Country__r.Name, Country__r.Local_Currency__c, Employer_Burden_Sub_Territory__c
                    FROM Employer_Burden_Calculation__c
                    WHERE Id IN :ebcIds];
        } catch (QueryException e) {
            System.debug('Error querying Employer Burden Calculation records: ' + e.getMessage());
            return;
        }

        Map<Id, Employer_Burden_Calculation__c> ebcMap = new Map<Id, Employer_Burden_Calculation__c>(ebcs);

        // Collect Country__c values
        Set<Id> countryIds = new Set<Id>();
        for (Employer_Burden_Calculation__c ebc : ebcs) {
            if (ebc.Country__c != null) {
                countryIds.add(ebc.Country__c);
            }
        }

        List<Employer_Burden_Component__c> components;
        try {
            components = [SELECT Id, Name, Rate__c, Custom_Note__c, No_Cap_Applies__c, Band_Start_Point__c, Band_Cap__c,
                          Country__c, Country__r.Name, /*Markup__c,*/ Employer_Burden_Sub_Territory__c,
                          Minimum_Income_Threshold__c, Maximum_Income_Threshold__c
                          FROM Employer_Burden_Component__c
                          WHERE Country__c IN :countryIds
                          AND Is_Active__c = TRUE
                          ORDER BY Country__c, Sequence__c];
        } catch (QueryException e) {
            System.debug('Error querying Employer Burden Components: ' + e.getMessage());
            return;
        }

        Map<Id, List<Employer_Burden_Component__c>> componentsByCountry = new Map<Id, List<Employer_Burden_Component__c>>();
        for (Employer_Burden_Component__c comp : components) {
            if (!componentsByCountry.containsKey(comp.Country__c)) {
                componentsByCountry.put(comp.Country__c, new List<Employer_Burden_Component__c>());
            }
            componentsByCountry.get(comp.Country__c).add(comp);
        }

        List<Calculation_Component__c> calCompsToDelete = new List<Calculation_Component__c>();
        try {
            calCompsToDelete = [SELECT Id FROM Calculation_Component__c WHERE Employer_Burden_Calculation__c IN :ebcIds];
            if (!calCompsToDelete.isEmpty()) {
                delete calCompsToDelete;
            }
        } catch (DmlException e) {
            System.debug('Error deleting existing Calculation Components: ' + e.getMessage());
            return;
        }

        List<Calculation_Component__c> calCompsToInsert = new List<Calculation_Component__c>();

        for (Employer_Burden_Calculation__c ebc : ebcs) {
            List<Employer_Burden_Component__c> countryComponents = componentsByCountry.get(ebc.Country__c);
            if (countryComponents == null) {
                continue;
            }

            for (Employer_Burden_Component__c comp : countryComponents) {
                if ((comp.Employer_Burden_Sub_Territory__c == null || comp.Employer_Burden_Sub_Territory__c == ebc.Employer_Burden_Sub_Territory__c)
                    && (comp.Minimum_Income_Threshold__c == null || comp.Minimum_Income_Threshold__c <= ebc.Annual_Income__c)
                    && (comp.Maximum_Income_Threshold__c == null || comp.Maximum_Income_Threshold__c > ebc.Annual_Income__c)) {

                    if (ebc.Country__r.Name == 'Germany') {
                        // Add any Germany-specific logic if needed.
                    }

                    Calculation_Component__c cc = new Calculation_Component__c(
                        Name = comp.Name,
                        Employer_Burden_Calculation__c = ebc.Id,
                        Employer_Burden_Component__c = comp.Id,
                        Rate__c = comp.Rate__c,
                        Note__c = comp.Custom_Note__c
                    );

                    cc.Applicable_Income__c = ebc.Annual_Income__c - (comp.Band_Start_Point__c != null ? comp.Band_Start_Point__c : 0);
                    if (comp.Band_Cap__c != null && comp.Band_Cap__c < ebc.Annual_Income__c) {
                        cc.Applicable_Income__c = comp.Band_Cap__c - (comp.Band_Start_Point__c != null ? comp.Band_Start_Point__c : 0);
                    }
                    if (cc.Applicable_Income__c < 0) {
                        cc.Applicable_Income__c = 0;
                    }

                    cc.Cost__c = cc.Applicable_Income__c * (comp.Rate__c / 100);
                    cc.of_Annual_Income__c = (ebc.Annual_Income__c > 0) ? (cc.Cost__c / ebc.Annual_Income__c) * 100 : 0;

                    // Optional markup logic:
                    //cc.that_is_Mark_Up__c = comp.Markup__c; 
                    // cc.Amount_that_is_Mark_up__c = cc.Cost__c * (comp.Markup__c / 100);

                    calCompsToInsert.add(cc);
                }
            }
        }

        if (!calCompsToInsert.isEmpty()) {
            try {
                insert calCompsToInsert;
            } catch (DmlException e) {
                System.debug('Error inserting Calculation Components: ' + e.getMessage());
            }
        }
    }
}