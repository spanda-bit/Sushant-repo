public with sharing class EmployerBurdenControllerV2 {

    public static Schema.SObjectType calcObj = Schema.getGlobalDescribe().get('Employer_Burden_Calculation__c');
    public static Map<String, Schema.SObjectField> calcFieldMap = calcObj.getDescribe().fields.getMap();
    
    
    @AuraEnabled(cacheable=true)
    public static Employer_Burden_Calculation__c getExistingCalculation(Id calculationId){
        if(calculationId == null){
            return null;
        }
        return [SELECT Id, 
        Annual_Income__c, 
        Country__r.Name, 
        Country__r.Local_Currency__c, 
        Country__c, Estimated_Annual_EB_Cost__c, 
        Total_Cost__c,
        Employer_Burden_Sub_Territory__c, 
        Residency_Status__c, 
        Has_compulsory_health_insurance__c,
        Irregular_Variable_income_incl_bonus__c, 
        Age_Bracket__c, 
        Supplemental_Pension_Plan_pillar_II__c,
        Pension_Premium__c, Employment_Agreement__c
        FROM Employer_Burden_Calculation__c
        WHERE Id = :calculationId
        LIMIT 1
        ];
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Calculation_Component__c> getExistingCalculationComponents(Id calculationId){
        if(calculationId == null){
            return null;
        }
        return [SELECT Id, 
        Name, 
        Rate__c, 
        of_Annual_Income__c, 
        Applicable_Income__c, 
        Cost__c, 
        Note__c, 
        Employer_Burden_Component__r.Name,
        Employer_Burden_Component__c
        FROM Calculation_Component__c
        WHERE Employer_Burden_Calculation__c = :calculationId
        ];
    }
    
    private static String generateComponentQuery(Employer_Burden_Calculation__c calc){
        List<String> fieldApiNames = EBC_CloneHelper.getObjectFieldNames();
        List<String> possibleFormFields = getPossibleFormFields();
        
        String query = 'SELECT ';
        for(String fieldName : fieldApiNames){
            query += fieldName +', ';
        }
        query = query.removeEnd(', ');
        query += ' FROM Employer_Burden_Component__c WHERE Country__c = \''+calc.Country__c+'\' AND Is_Active__c = true ';
        // Build dynamic filters
        for(String fieldName : possibleFormFields){
            String fieldValue = calc.get(fieldName) == null ? '': (String)calc.get(fieldName);
            query += ' AND ('+fieldName+' = \'' + fieldValue + '\' OR '+fieldName+' = null) ';
        }
        query += ' ORDER BY Sequence__c ASC';
        System.debug(query);
        return query; 
    }
    
    @AuraEnabled 
    public static List<Calculation_Component__c> employerBurdenCalculationv3(String formFieldsJSON, String countryName){
        // unpack JSON passed from LWC form into calculation record
        Employer_Burden_Calculation__c calc = (Employer_Burden_Calculation__c)JSON.deserialize(formFieldsJSON, Employer_Burden_Calculation__c.class);
        // make unique name
        calc.Name = countryName + '_' + String.valueOf(calc.Annual_Income__c.setScale(0)) + '_' + Datetime.now().format('dd-MM-yyyy');
        System.debug(calc);
        try{
            insert calc;
        }catch(DmlException e) {
            System.debug('Employer Burden Calculation insert failed. The following exception has occurred: ' + e.getMessage());
        }
        
        // Generate component query & get components
        String componentQuery = generateComponentQuery(calc);
        List<Employer_Burden_Component__c> components;
        try {
            components = Database.query(componentQuery);
            System.debug(components);
        } catch (QueryException qe) {
            System.debug(LoggingLevel.ERROR, 'Query Error: ' + qe.getMessage() + '\nQuery: ' + componentQuery);
        }

        // --- Perform Calculations ---
        List<Calculation_Component__c> calcComponents = new List<Calculation_Component__c>();
        Decimal burdenAdditional = 0;
        // Map for storing aggregated values for each calculation group
        Map<String, Decimal> groupedValues = new Map<String, Decimal>();

        for (Employer_Burden_Component__c component : components) {
            Decimal baseForComponentCalculation;
            String appliesTo = component.Applies_to__c;
            Decimal irregularVarIncome = calc.Irregular_Variable_income_incl_bonus__c;
            Decimal annualSalary = calc.Annual_Income__c;
            Decimal pensionPremium = calc.Pension_Premium__c;

            // --- Reference Logic: Part 1 - Determine base income ---
            String refGroup = component.Reference_Calculation_Group__c;
            String refLogic = component.Reference_Calculation_Logic__c;
            Decimal groupValue = (String.isNotBlank(refGroup) && groupedValues.containsKey(refGroup)) ? groupedValues.get(refGroup) : 0;
            
            // If logic is to use the group value as the *entire* applicable income (France scenario)
            if (refLogic == 'Use Group Cost as Applicable Income') {
                baseForComponentCalculation = groupValue;
            } else {
                // Standard logic to determine the base for calculation
                if (appliesTo == 'Variable') {
                    baseForComponentCalculation = irregularVarIncome;
                } else if (appliesTo == 'Base') {
                    baseForComponentCalculation = annualSalary;
                } else if (appliesTo == 'Base + Variable') {
                    baseForComponentCalculation = annualSalary + irregularVarIncome;
                } else if (appliesTo == 'Pension') {
                    baseForComponentCalculation = pensionPremium;
                } else {
                    baseForComponentCalculation = annualSalary; // Default
                }
            }

            // --- Reference Logic: Part 2 - Modify base income ---
            // If logic is to *add* the group value to the income (Netherlands scenario)
            if (refLogic == 'Add Group Cost to Applicable Income') {
                baseForComponentCalculation += groupValue;
            }

            // Eligibility Checks
            if ((component.Maximum_Income_Threshold__c != null && baseForComponentCalculation > component.Maximum_Income_Threshold__c) ||
                (component.Minimum_Income_Threshold__c != null && baseForComponentCalculation < component.Minimum_Income_Threshold__c)) {
                continue; // Skip component if income is outside thresholds
            }

            // --- Calculation Logic ---
            Decimal bandStart = component.Band_Start_Point__c != null ? component.Band_Start_Point__c : 0;
            Decimal bandCap = component.Band_Cap__c;

            // --- Reference Logic: Part 3 - Modify calculation parameters ---
            // If logic is to use group value to alter the band cap (Singapore scenario)
            if (refLogic == 'Subtract Group Value from Band Cap') {
                // The new effective cap is the component's cap reduced by the referenced group's value.
                bandCap = (bandCap != null ? bandCap : 0) - groupValue;
            }

            if (bandCap == null) {
                bandCap = baseForComponentCalculation;
            }

            Decimal applicableIncome;

            // Check for the special 'clamped' calculation logic for Spain Social Security
            if ('Base (Clamped)'.equalsIgnoreCase(component.Applies_to__c)) {
                // This logic implements: MIN(Band_Cap, MAX(Band_Start, Salary))
                // The 'applicableIncome' is the base salary clamped between the start point and the cap.
                // The rate is then applied to this entire clamped amount.
                applicableIncome = Math.min(
                    bandCap,
                    Math.max(bandStart, baseForComponentCalculation)
                );

            } else {
                // Standard logic: Calculate cost on the portion of income within the band.
                Decimal incomeAfterCap = Math.min(baseForComponentCalculation, bandCap);
                Decimal incomeInBand = incomeAfterCap - bandStart;
                applicableIncome = Math.max(0, incomeInBand);
            }

            if (applicableIncome > 0) {
                Decimal rate = component.Rate__c != null ? component.Rate__c : 0;
                if (rate == 0) continue;

                Decimal cost = applicableIncome * (rate / 100);

                if (component.Max_Cost__c != null && cost > component.Max_Cost__c) {
                    cost = component.Max_Cost__c;
                }
                if (cost == 0) continue;

                burdenAdditional += cost;

                // --- Contribution Logic: Update the group map with this component's result ---
                String contributionGroup = component.Calculation_Group_Name__c;
                if (String.isNotBlank(contributionGroup)) {
                    Decimal valueToContribute = 0;
                    // The value contributed depends on the group's naming convention
                    if (contributionGroup.endsWithIgnoreCase('_COST')) {
                        valueToContribute = cost;
                    } else if (contributionGroup.endsWithIgnoreCase('_APPL_INC')) {
                        valueToContribute = applicableIncome;
                    }
                    
                    if (valueToContribute != 0) {
                        Decimal currentTotal = groupedValues.containsKey(contributionGroup) ? groupedValues.get(contributionGroup) : 0;
                        groupedValues.put(contributionGroup, currentTotal + valueToContribute);
                    }
                }

                // Create the result record
                calcComponents.add(new Calculation_Component__c(
                    Employer_Burden_Calculation__c = calc.Id,
                    Employer_Burden_Component__c = component.Id,
                    Applicable_Income__c = applicableIncome.setScale(2),
                    Name = component.Name,
                    Rate__c = component.Rate__c != null ? component.Rate__c : 0,
                    Cost__c = cost.setScale(2),
                    Note__c = component.Custom_Note__c,
                    of_Annual_Income__c = (annualSalary > 0) ? (cost / annualSalary) : 0,
                    Sequence__c = component.Sequence__c,
                    // Copy new field values for auditing
                    Calculation_Group_Name__c = component.Calculation_Group_Name__c,
                    Reference_Calculation_Group__c = component.Reference_Calculation_Group__c,
                    Reference_Calculation_Logic__c = component.Reference_Calculation_Logic__c,
                    Included_In_Total__c = component.Include_In_Total__c // Map the new field value
                ));
            }
        }

    
        if (!calcComponents.isEmpty()) {
            try{
                System.debug(calcComponents);
                insert calcComponents;
            }catch(DmlException e) {
                System.debug('The following exception has occurred: ' + e.getMessage());
            }
        }
        
        return calcComponents;     
    }

    @AuraEnabled(cacheable=true)
    public static List<CountryWrapper> getCountryOptions() {
        List<CountryWrapper> options = new List<CountryWrapper>();
        
        try {
            // Query only countries that are referenced in Employer_Burden_Component__c
            Set<Id> countryIds = new Set<Id>();
            for (AggregateResult ar : [SELECT 
                Country__c 
                FROM Employer_Burden_Component__c 
                WHERE Country__c != NULL 
                AND Is_Active__c = TRUE GROUP BY Country__c
            ]) {
                countryIds.add((Id)ar.get('Country__c'));
            }
            System.debug(countryIds);
            System.debug(countryIds.size());
            // Query sub-territories & map to parent country
            Map<String, List<Employer_Burden_Sub_Territory__c>> countryIdToSubTerritories = new Map<String, List<Employer_Burden_Sub_Territory__c>>();
            for(Employer_Burden_Sub_Territory__c t : [SELECT Id, Name, Country__c FROM Employer_Burden_Sub_Territory__c]){
                if(countryIdToSubTerritories.keyset().contains(t.Country__c)){
                    countryIdToSubTerritories.get(t.Country__c).add(t);
                }
                else{
                    countryIdToSubTerritories.put(t.Country__c, new List<Employer_Burden_Sub_Territory__c>{t});
                }
            }
            System.debug(countryIdToSubTerritories);
            // Now fetch those countries
            if (!countryIds.isEmpty()) {
                List<Country__c> countries = [SELECT Id,
                Name, 
                Employer_Burden_Form_Fields__c, 
                Required_Employer_Burden_Form_Fields__c, 
                Local_Currency__c
                FROM Country__c
                WHERE Id IN :countryIds
                ORDER BY Name
                ];
                
                for (Country__c country : countries) {
                    CountryWrapper cw = new CountryWrapper(country, countryIdToSubTerritories);
                    options.add(cw);
                }
            }
            System.debug(options);
        } catch (Exception e) {
             System.debug('Error fetching country options: ' + e.getMessage());
             throw new AuraHandledException('Error loading countries: ' + e.getMessage());
        }
        
        return options;
    }

    public static List<FormFieldWrapper> enrichFormFields(List<String> formFields){
        List<FormFieldWrapper> output = new List<FormFieldWrapper>();
        for(String field : formFields){
            Schema.SObjectField schemaField = calcFieldMap.get(field.toLowerCase());
            Schema.DescribeFieldResult fieldInfo = schemaField.getDescribe();
            FormFieldWrapper formField = new FormFieldWrapper();
            formField.apiName = fieldInfo.getName();
            formField.label = fieldInfo.getLabel();
            formField.type = String.valueOf(fieldInfo.getType());
            formField.value = '';
            output.add(formField);
            System.debug(formField);
        }
        System.debug(output);
        return output;
    }

    private static List<String> getPossibleFormFields(){
        List<String> allFields = new List<String>();
        List<String> dedupedFields = new List<String>();
        for(Country__c c : [SELECT 
            Employer_Burden_Form_Fields__c 
            FROM Country__c 
            WHERE Employer_Burden_Form_Fields__c != NULL                   
        ]){
            String fValue = c.Employer_Burden_Form_Fields__c;
            if(fValue != null && fValue != ''){
                allFields.addAll(fValue.trim().replaceAll('(\\s+)', '').split(','));
            }
        }
        for(String f : allFields){
            if(!dedupedFields.contains(f) && f!='Annual_Income__c' && f!= 'Irregular_Variable_income_incl_bonus__c' && f!='Pension_Premium__c'){
                dedupedFields.add(f);
            }
        }
        System.debug(dedupedFields);
        return dedupedFields;
    }

    public class CountryWrapper{
        @AuraEnabled public Id value;
        @AuraEnabled public String label;
        //@AuraEnabled public List<Map<String,Object>> formFields;
        @AuraEnabled public List<FormFieldWrapper> formFields;
        @AuraEnabled public List<String> requiredFields;
        @AuraEnabled public String localCurrency;
        @AuraEnabled public List<Employer_Burden_Sub_Territory__c> subTerritories;
        @AuraEnabled public Boolean hasSubTerritories;
        
        public CountryWrapper(Country__c country, Map<String, List<Employer_Burden_Sub_Territory__c>> countryIdToSubTerritories){
            this.value = country.Id;
            this.label = country.Name;
            this.formFields = country.Employer_Burden_Form_Fields__c == null || country.Employer_Burden_Form_Fields__c == '' ? new List<FormFieldWrapper>() : enrichFormFields(country.Employer_Burden_Form_Fields__c.trim().replaceAll('(\\s+)', '').split(','));
            this.requiredFields = country.Required_Employer_Burden_Form_Fields__c == null || country.Required_Employer_Burden_Form_Fields__c == '' ? new List<String>() : country.Required_Employer_Burden_Form_Fields__c.trim().replaceAll('(\\s+)', '').split(',');
            this.localCurrency = country.Local_Currency__c;
            if(countryIdToSubTerritories.keyset().contains(country.Id)){
                this.subTerritories = countryIdToSubTerritories.get(country.Id);
                this.hasSubTerritories = true;
            }
            else{
                this.subTerritories = null;
                this.hasSubTerritories = false;
            }
        }
    }

    public class FormFieldWrapper {
        @AuraEnabled
        public String label { get; set; }
        @AuraEnabled
        public String apiName { get; set; }
        @AuraEnabled
        public String type { get; set; }
        @AuraEnabled
        public String value { get; set; }
}

}