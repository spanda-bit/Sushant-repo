public class callEmployerBurdenCalculator {

    @InvocableMethod(label='Calculate Employer Burden' description='Calculates employer burden components based on a given Employer Burden Calculation record ID.')
    public static void calculateBurden(List<Id> employerBurdenCalculationIds) {
        // Ensure that a single ID is passed from the Flow
        if (employerBurdenCalculationIds == null || employerBurdenCalculationIds.isEmpty()) {
            return;
        }

        Id ebccId = employerBurdenCalculationIds[0];

        Employer_Burden_Calculation__c ebcc = [SELECT Id, Annual_Income__c, Country__c FROM Employer_Burden_Calculation__c
            WHERE Id = :ebccId LIMIT 1];

        // If no record is found, there's nothing to process
        if (ebcc == null) {
            return;
        }

        List <Employer_Burden_Component__c> comps =
            [SELECT Id, Name, Rate__c, Custom_Note__c, No_Cap_Applies__c, Band_Start_Point__c, Band_Cap__c
             FROM Employer_Burden_Component__c
             WHERE Country__c = :ebcc.Country__c
             AND (Minimum_Income_Threshold__c = null OR Minimum_Income_Threshold__c <= :ebcc.Annual_Income__c)
             AND (Maximum_Income_Threshold__c = null OR Maximum_Income_Threshold__c > :ebcc.Annual_Income__c)
             ORDER BY Sequence__c
            ];

        List<Calculation_Component__c> calcoms = new List<Calculation_Component__c>();

        // Delete existing Calculation_Component__c records to prevent duplicates on recalculation
        List<Calculation_Component__c> calcomsOld = [SELECT Id FROM Calculation_Component__c
                                                     WHERE Employer_Burden_Calculation__c = :ebcc.Id];
        if (!calcomsOld.isEmpty()) {
            delete calcomsOld;
        }

        for(Employer_Burden_Component__c comp : comps){
            Calculation_Component__c cc = new Calculation_Component__c(
                Name = comp.Name,
                Employer_Burden_Calculation__c = ebcc.Id,
                Employer_Burden_Component__c = comp.Id,
                Rate__c = comp.Rate__c,
                Note__c = comp.Custom_Note__c
            );

            // Ensure Band_Start_Point__c is not null before proceeding
            if (comp.Band_Start_Point__c == null) {
                // You might want to add error handling or a debug statement here
                // if this scenario should not happen, or if it should be handled differently.
                continue; // Skip this component if critical data is missing
            }

            cc.Applicable_Income__c = ebcc.Annual_Income__c - comp.Band_Start_Point__c;

            if(comp.Band_Cap__c != null && comp.Band_Cap__c < ebcc.Annual_Income__c){
                cc.Applicable_Income__c = comp.Band_Cap__c - comp.Band_Start_Point__c;
            }

            cc.Cost__c = cc.Applicable_Income__c * (comp.Rate__c / 100);

            // Avoid division by zero if Annual_Income__c is zero
            if (ebcc.Annual_Income__c != null && ebcc.Annual_Income__c != 0) {
                cc.of_Annual_Income__c = (cc.Cost__c / ebcc.Annual_Income__c) * 100;
            } else {
                cc.of_Annual_Income__c = 0; // Or handle as appropriate if income is zero
            }

            calcoms.add(cc);
        }

        if (!calcoms.isEmpty()) {
            insert calcoms;
        }
    }
}