public with sharing class EmployerBurdenControllerBACKUP{

    @AuraEnabled
    public static Map<String, String> employerBurdenCalculationv2(
        Id country,
        Id subTerritoryId,
        Decimal annualSalary,
        List<Map<String, String>> picklistComponents
    ) {
        Map<String, String> result = new Map<String, String>();

        if (country == null || annualSalary == null) {
            result.put('status', 'error');
            result.put('message', 'Country and Annual Salary are required.');
            return result;
        }

        // --- Convert picklist input into a map ---
        Map<String, String> picklistMap = new Map<String, String>();
        if (picklistComponents != null) {
            for (Map<String, String> entry : picklistComponents) {
                if (entry.containsKey('API') && entry.containsKey('SELECTED_VALUE')) {
                    picklistMap.put(entry.get('API'), entry.get('SELECTED_VALUE'));
                }
            }
        }

        // --- Extract and safely convert decimal inputs ---
        Decimal irregularVarIncome = 0;
        try {
            String irregularVarIncomeStr = picklistMap.get('Irregular_Variable_income_incl_bonus__c');
            if (String.isNotBlank(irregularVarIncomeStr)) {
                irregularVarIncome = Decimal.valueOf(irregularVarIncomeStr);
            }
        } catch (Exception e) {
            System.debug('Error converting Irregular_Variable_income_incl_bonus__c to Decimal: ' + e.getMessage());
        }

        Decimal pensionPremium = 0;
        try {
            String pensionPremiumStr = picklistMap.get('Pension_Premium__c');
            if (String.isNotBlank(pensionPremiumStr)) {
                pensionPremium = Decimal.valueOf(pensionPremiumStr);
            }
        } catch (Exception e) {
            System.debug('Error converting Pension_Premium__c to Decimal: ' + e.getMessage());
        }

        // --- Get picklist values for query filters ---
        String healthInsurance = picklistMap.get('Has_compulsory_health_insurance__c');
        String residency = picklistMap.get('Residency_Status__c');
        String ageBracketVal = picklistMap.get('Age_Bracket__c');
        String suppPensionVal = picklistMap.get('Supplemental_Pension_Plan_pillar_II__c');
        String empAgreementVal = picklistMap.get('Employment_Agreement__c');

        // --- Build SOQL Query with new grouping fields ---
        String query = 'SELECT Id, Name, Rate__c, Band_Start_Point__c, Band_Cap__c, ' +
            'Minimum_Income_Threshold__c, Maximum_Income_Threshold__c, ' +
            'Max_Cost__c, Custom_Note__c, Applicable_Band_Cap__c, ' +
            'Has_Compulsory_Health_Insurance__c, Residency_Status__c, ' +
            'Age_Bracket__c, Supplemental_Pension_Plan_pillar_II__c, Employment_Agreement__c, ' +
            'Applies_to__c, Sequence__c, ' +
            'Calculation_Group_Name__c, Reference_Calculation_Group__c, Reference_Calculation_Logic__c ' + // New fields
            'FROM Employer_Burden_Component__c WHERE Country__c = :country ' +
            'AND Is_Active__c = true ';

        if (subTerritoryId != null) {
            query += 'AND (Employer_Burden_Sub_Territory__c = :subTerritoryId OR Employer_Burden_Sub_Territory__c = null) ';
        } else {
            query += 'AND Employer_Burden_Sub_Territory__c = null ';
        }

        // Build dynamic filters
        List<String> conditions = new List<String>();
        if (String.isNotBlank(healthInsurance)) {
            conditions.add('(Has_Compulsory_Health_Insurance__c = :healthInsurance OR Has_Compulsory_Health_Insurance__c = null)');
        }
        if (String.isNotBlank(residency)) {
            conditions.add('(Residency_Status__c = :residency OR Residency_Status__c = null)');
        }
        if (String.isNotBlank(ageBracketVal)) {
            conditions.add('(Age_Bracket__c = :ageBracketVal OR Age_Bracket__c = null)');
        }
        if (String.isNotBlank(suppPensionVal)) {
            conditions.add('(Supplemental_Pension_Plan_pillar_II__c = :suppPensionVal OR Supplemental_Pension_Plan_pillar_II__c = null)');
        }
        if (String.isNotBlank(empAgreementVal)) {
            conditions.add('(Employment_Agreement__c = :empAgreementVal OR Employment_Agreement__c = null)');
        }

        if (!conditions.isEmpty()) {
            query += ' AND (' + String.join(conditions, ' AND ') + ')';
        }
        query += ' ORDER BY Sequence__c ASC NULLS LAST';

        List<Employer_Burden_Component__c> components;
        try {
            components = Database.query(query);
        } catch (QueryException qe) {
            result.put('status', 'error');
            result.put('message', 'Error querying components: ' + qe.getMessage());
            return result;
        }

        // --- Create Calculation Record ---
        Employer_Burden_Calculation__c calc = new Employer_Burden_Calculation__c(
            Annual_Income__c = annualSalary,
            Country__c = country,
            Employer_Burden_Sub_Territory__c = subTerritoryId,
            Has_compulsory_health_insurance__c = healthInsurance,
            Residency_Status__c = residency,
            Irregular_Variable_income_incl_bonus__c = irregularVarIncome,
            Age_Bracket__c = ageBracketVal,
            Supplemental_Pension_Plan_pillar_II__c = suppPensionVal,
            Employment_Agreement__c = empAgreementVal,
            Pension_Premium__c = pensionPremium
        );
        insert calc;

        // --- Perform Calculations ---
        List<Calculation_Component__c> calcComponents = new List<Calculation_Component__c>();
        Decimal burdenAdditional = 0;
        // Map for storing aggregated values for each calculation group
        Map<String, Decimal> groupedValues = new Map<String, Decimal>();

        for (Employer_Burden_Component__c component : components) {
            Decimal baseForComponentCalculation;
            String appliesTo = component.Applies_to__c;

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

            Decimal incomeAfterCap = Math.min(baseForComponentCalculation, bandCap);
            Decimal incomeInBand = incomeAfterCap - bandStart;
            Decimal applicableIncome = Math.max(0, incomeInBand);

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
                    Rate__c = rate,
                    Cost__c = cost.setScale(2),
                    Note__c = component.Custom_Note__c,
                    of_Annual_Income__c = (annualSalary > 0) ? (cost / annualSalary) * 100 : 0,
                    Sequence__c = component.Sequence__c,
                    // Copy new field values for auditing
                    Calculation_Group_Name__c = component.Calculation_Group_Name__c,
                    Reference_Calculation_Group__c = component.Reference_Calculation_Group__c,
                    Reference_Calculation_Logic__c = component.Reference_Calculation_Logic__c
                ));
            }
        }

        if (!calcComponents.isEmpty()) {
            insert calcComponents;
        }

        Decimal totalEmployerBurden = annualSalary + burdenAdditional + irregularVarIncome + pensionPremium;
        Decimal burdenPercentage = (annualSalary > 0) ? (burdenAdditional / annualSalary) * 100 : 0;
        Decimal TotalEmployerBurdenOnTopVar = totalEmployerBurden - annualSalary;
        Decimal benefitEstimatePercentage = (annualSalary > 0) ? (TotalEmployerBurdenOnTopVar / annualSalary) * 100 : 0;

        result.put('status', 'success');
        result.put('message', 'Calculation done and saved');
        result.put('burdenAdditional', String.valueOf(burdenAdditional.setScale(2)));
        result.put('totalEmployerBurden', String.valueOf(totalEmployerBurden.setScale(2)));
        result.put('burdenPercentage', String.valueOf(burdenPercentage.setScale(2)));
        result.put('TotalEmployerBurdenOnTop', String.valueOf(TotalEmployerBurdenOnTopVar.setScale(2)));
        result.put('benefitEstimatePercentage', String.valueOf(benefitEstimatePercentage.setScale(2)));
        result.put('calculationId', calc.Id);

        return result;
    }


    /*
    @AuraEnabled
    public static Map<String, String> employerBurdenCalculationv2(
        Id country,
        Id subTerritoryId,
        Decimal annualSalary,
        List<Map<String, String>> picklistComponents
    ) {
        Map<String, String> result = new Map<String, String>();

        if (country == null || annualSalary == null) {
            result.put('status', 'error');
            result.put('message', 'Country and Annual Salary are required.');
            return result;
        }

        // --- Convert picklist input into a map ---
        Map<String, String> picklistMap = new Map<String, String>();
        if (picklistComponents != null) {
            for (Map<String, String> entry : picklistComponents) {
                if (entry.containsKey('API') && entry.containsKey('SELECTED_VALUE')) {
                    picklistMap.put(entry.get('API'), entry.get('SELECTED_VALUE'));
                }
            }
        }

        // --- Extract and safely convert decimal inputs ---
        Decimal irregularVarIncome = 0;
        try {
            String irregularVarIncomeStr = picklistMap.get('Irregular_Variable_income_incl_bonus__c');
            if (String.isNotBlank(irregularVarIncomeStr)) {
                irregularVarIncome = Decimal.valueOf(irregularVarIncomeStr);
            }
        } catch (Exception e) {
            System.debug('Error converting Irregular_Variable_income_incl_bonus__c to Decimal: ' + e.getMessage());
        }

        Decimal pensionPremium = 0;
        try {
            String pensionPremiumStr = picklistMap.get('Pension_Premium__c');
            if (String.isNotBlank(pensionPremiumStr)) {
                pensionPremium = Decimal.valueOf(pensionPremiumStr);
            }
        } catch (Exception e) {
            System.debug('Error converting Pension_Premium__c to Decimal: ' + e.getMessage());
        }

        // --- Get picklist values for query filters ---
        String healthInsurance = picklistMap.get('Has_compulsory_health_insurance__c');
        String residency = picklistMap.get('Residency_Status__c');
        String ageBracketVal = picklistMap.get('Age_Bracket__c');
        String suppPensionVal = picklistMap.get('Supplemental_Pension_Plan_pillar_II__c');
        String empAgreementVal = picklistMap.get('Employment_Agreement__c');

        // --- Build SOQL Query ---
        String query = 'SELECT Id, Name, Rate__c, Band_Start_Point__c, Band_Cap__c, ' +
            'Minimum_Income_Threshold__c, Maximum_Income_Threshold__c, ' +
            'Max_Cost__c, Custom_Note__c, Applicable_Band_Cap__c, ' +
            'Has_Compulsory_Health_Insurance__c, Residency_Status__c, ' +
            'Age_Bracket__c, Supplemental_Pension_Plan_pillar_II__c, Employment_Agreement__c, ' +
            'Applies_to__c, Sequence__c ' +
            'FROM Employer_Burden_Component__c WHERE Country__c = :country ' +
            'AND Is_Active__c = true ';

        if (subTerritoryId != null) {
            query += 'AND (Employer_Burden_Sub_Territory__c = :subTerritoryId OR Employer_Burden_Sub_Territory__c = null) ';
        } else {
            query += 'AND Employer_Burden_Sub_Territory__c = null ';
        }

        // Build dynamic filters
        List<String> conditions = new List<String>();
        if (String.isNotBlank(healthInsurance)) {
            conditions.add('(Has_Compulsory_Health_Insurance__c = :healthInsurance OR Has_Compulsory_Health_Insurance__c = null)');
        }
        if (String.isNotBlank(residency)) {
            conditions.add('(Residency_Status__c = :residency OR Residency_Status__c = null)');
        }
        if (String.isNotBlank(ageBracketVal)) {
            conditions.add('(Age_Bracket__c = :ageBracketVal OR Age_Bracket__c = null)');
        }
        if (String.isNotBlank(suppPensionVal)) {
            conditions.add('(Supplemental_Pension_Plan_pillar_II__c = :suppPensionVal OR Supplemental_Pension_Plan_pillar_II__c = null)');
        }
        if (String.isNotBlank(empAgreementVal)) {
            conditions.add('(Employment_Agreement__c = :empAgreementVal OR Employment_Agreement__c = null)');
        }

        if (!conditions.isEmpty()) {
            // Correctly join conditions with AND for proper filtering
            query += ' AND (' + String.join(conditions, ' AND ') + ')';
        }
        // Order by Sequence to ensure dependent calculations run correctly
        query += ' ORDER BY Sequence__c ASC NULLS LAST';

        List<Employer_Burden_Component__c> components;
        try {
            components = Database.query(query);
        } catch (QueryException qe) {
            result.put('status', 'error');
            result.put('message', 'Error querying components: ' + qe.getMessage());
            return result;
        }

        // --- Create Calculation Record ---
        Employer_Burden_Calculation__c calc = new Employer_Burden_Calculation__c(
            Annual_Income__c = annualSalary,
            Country__c = country,
            Employer_Burden_Sub_Territory__c = subTerritoryId,
            Has_compulsory_health_insurance__c = healthInsurance,
            Residency_Status__c = residency,
            Irregular_Variable_income_incl_bonus__c = irregularVarIncome,
            Age_Bracket__c = ageBracketVal,
            Supplemental_Pension_Plan_pillar_II__c = suppPensionVal,
            Employment_Agreement__c = empAgreementVal,
            Pension_Premium__c = pensionPremium
        );
        insert calc;

        // --- Perform Calculations ---
        List<Calculation_Component__c> calcComponents = new List<Calculation_Component__c>();
        Decimal burdenAdditional = 0;
        // This map stores applicable income from a primary component (e.g., 'Base')
        // to be used by a dependent component (e.g., 'Variable')
        Map<String, Decimal> applicableIncomeByAppliesTo = new Map<String, Decimal>();

        for (Employer_Burden_Component__c component : components) {
            Decimal baseForComponentCalculation;
            String appliesTo = component.Applies_to__c;

            if (appliesTo == 'Variable') {
                baseForComponentCalculation = irregularVarIncome;
            } else if (appliesTo == 'Base') {
                baseForComponentCalculation = annualSalary;
            } else if (appliesTo == 'Base + Variable') {
                baseForComponentCalculation = annualSalary + irregularVarIncome;
            } else if (appliesTo == 'Pension') {
                baseForComponentCalculation = pensionPremium;
            } else {
                // Default to Base if null or unexpected value
                baseForComponentCalculation = annualSalary;
            }

            // Eligibility Checks
            if ((component.Maximum_Income_Threshold__c != null && baseForComponentCalculation > component.Maximum_Income_Threshold__c) ||
                (component.Minimum_Income_Threshold__c != null && baseForComponentCalculation < component.Minimum_Income_Threshold__c)) {
                continue; // Skip component if income is outside thresholds
            }

            // --- Dependent Calculation Logic ---
            Decimal bandStart = component.Band_Start_Point__c != null ? component.Band_Start_Point__c : 0;
            Decimal bandCap = component.Band_Cap__c;

            // Check if this component's cap depends on another (e.g., CPF on bonus depends on CPF for base)
            if (appliesTo == 'Variable' && applicableIncomeByAppliesTo.containsKey('Base')) {
                Decimal baseApplicableIncome = applicableIncomeByAppliesTo.get('Base');
                Decimal overallCap = component.Band_Cap__c != null ? component.Band_Cap__c : 0;
                // The new effective cap is the remainder from the overall cap
                bandCap = overallCap - baseApplicableIncome;
            }
            
            if (bandCap == null) {
                bandCap = baseForComponentCalculation;
            }

            Decimal incomeAfterCap = Math.min(baseForComponentCalculation, bandCap);
            Decimal incomeInBand = incomeAfterCap - bandStart;
            Decimal applicableIncome = Math.max(0, incomeInBand);

            // Store this component's applicable income in case another component depends on it
            if (appliesTo != null) {
                applicableIncomeByAppliesTo.put(appliesTo, applicableIncome);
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

                Decimal percentOfIncome = (annualSalary > 0) ? (cost / annualSalary) * 100 : 0;

                calcComponents.add(new Calculation_Component__c(
                    Employer_Burden_Calculation__c = calc.Id,
                    Employer_Burden_Component__c = component.Id,
                    Applicable_Income__c = applicableIncome.setScale(2),
                    Rate__c = rate,
                    Cost__c = cost.setScale(2),
                    Note__c = component.Custom_Note__c,
                    of_Annual_Income__c = percentOfIncome.setScale(4),
                    Sequence__c = component.Sequence__c
                ));
            }
        }

        if (!calcComponents.isEmpty()) {
            insert calcComponents;
        }

        //looks like its not used
        //Decimal totalDirectCompensation = annualSalary + irregularVarIncome;
        Decimal totalEmployerBurden = annualSalary + burdenAdditional + irregularVarIncome + pensionPremium;
        Decimal burdenPercentage = (annualSalary > 0) ? (burdenAdditional / annualSalary) * 100 : 0;
        Decimal TotalEmployerBurdenOnTopVar = totalEmployerBurden - annualSalary;
        result.put('status', 'success');
        result.put('message', 'Calculation done and saved');
        result.put('burdenAdditional', String.valueOf(burdenAdditional.setScale(2)));
        result.put('totalEmployerBurden', String.valueOf(totalEmployerBurden.setScale(2)));
        result.put('burdenPercentage', String.valueOf(burdenPercentage.setScale(2)));
        result.put('TotalEmployerBurdenOnTop', String.valueOf(TotalEmployerBurdenOnTopVar.setScale(2))); // Return new field
        result.put('calculationId', calc.Id);

        return result;
    }*/


    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getExistingCalculation(Id calculationId) {
        Map<String, Object> result = new Map<String, Object>();

        Employer_Burden_Calculation__c calc = [
            SELECT Id, Annual_Income__c, Country__r.Name, Country__r.Local_Currency__c, Country__c, Estimated_Annual_EB_Cost__c, Total_Cost__c,
                Employer_Burden_Sub_Territory__c, Residency_Status__c, Has_compulsory_health_insurance__c,
                Irregular_Variable_income_incl_bonus__c, Age_Bracket__c, Supplemental_Pension_Plan_pillar_II__c,
                Pension_Premium__c, Employment_Agreement__c, Benefit_Estimate_Percentage__c,
                Total_Employer_Burden_on_top_of_salary__c
            FROM Employer_Burden_Calculation__c
            WHERE Id = :calculationId
            LIMIT 1
        ];

        List<Calculation_Component__c> components = [
            SELECT Id, Name, Rate__c, of_Annual_Income__c, Applicable_Income__c, Cost__c, Note__c, Employer_Burden_Component__r.Name,
                Employer_Burden_Component__c
            FROM Calculation_Component__c
            WHERE Employer_Burden_Calculation__c = :calc.Id
        ];

        List<ComponentWrapper> wrappedComponents = new List<ComponentWrapper>();
        for (Calculation_Component__c comp : components) {
            wrappedComponents.add(new ComponentWrapper(comp));
        }

        result.put('calculation', calc); // optional: wrap this too if needed
        result.put('components', wrappedComponents);
        return result;
    }

    @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> getCalculationComponents(Id calculationId) {
        List<Map<String, Object>> componentDetails = new List<Map<String, Object>>();
        //for (Calculation_Component__c cc : [SELECT Id, Employer_Burden_Component__r.Name, Cost__c, of_Annual_Income__c, Note__c FROM Calculation_Component__c WHERE Employer_Burden_Calculation__c = :calculationId ORDER BY Employer_Burden_Component__r.Name]) {
        for (Calculation_Component__c cc : [SELECT Id, Employer_Burden_Component__r.Name, Cost__c, of_Annual_Income__c, Note__c FROM Calculation_Component__c WHERE Employer_Burden_Calculation__c = :calculationId ORDER BY Sequence__c ASC]) {
            Map<String, Object> componentMap = new Map<String, Object>();
            componentMap.put('Id', cc.Id);
            componentMap.put('Name', cc.Employer_Burden_Component__r.Name);
            componentMap.put('TotalCost', cc.Cost__c);
            componentMap.put('Percentage', cc.of_Annual_Income__c / 100); // Convert percentage to decimal for formatted-number
            componentMap.put('Notes', cc.Note__c);
            componentDetails.add(componentMap);
        }
        return componentDetails;
    }

    @AuraEnabled
    public static Map<String, String> calculateEmployerBurden(String country, String subTerritory, Decimal annualSalary) {

        List<Employer_Burden_Component__c> components = [
            SELECT Id, Name, Country__c, Rate__c, Custom_Note__c, Max_Cost__c, Maximum_Income_Threshold__c, Minimum_Income_Threshold__c
            FROM Employer_Burden_Component__c
            WHERE Employer_Burden_Sub_Territory__r.Name = :subTerritory AND Country__c = :country
            ORDER BY Name
        ];

        Decimal burdenAdditional = 0;

        for (Employer_Burden_Component__c component : components) {
            Decimal minThreshold = component.Minimum_Income_Threshold__c != null ? component.Minimum_Income_Threshold__c : 0;
            Decimal maxThreshold = component.Maximum_Income_Threshold__c != null ? component.Maximum_Income_Threshold__c : annualSalary;
            Decimal applicableSalary = Math.min(annualSalary, maxThreshold) - minThreshold;

            if (applicableSalary > 0) {
                Decimal rate = component.Rate__c != null ? component.Rate__c : 0;
                Decimal cost = applicableSalary * rate;

                if (component.Max_Cost__c != null && cost > component.Max_Cost__c) {
                    cost = component.Max_Cost__c;
                }

                burdenAdditional += cost;
            }
        }

        Decimal totalEmployerBurden = annualSalary + burdenAdditional;
        Decimal burdenPercentage = burdenAdditional / annualSalary;

        Map<String, String> result = new Map<String, String>();
        result.put('status', 'success');
        result.put('message', 'Calculation done');
        result.put('burdenAdditional', String.valueOf(burdenAdditional.setScale(2)));
        result.put('totalEmployerBurden', String.valueOf(totalEmployerBurden.setScale(2)));
        result.put('burdenPercentage', String.valueOf((burdenPercentage * 100).setScale(2)));

        return result;
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getPicklistValues(String objectApiName, String fieldApiName) {
        List<String> values = new List<String>();
        Schema.SObjectType targetType = Schema.getGlobalDescribe().get(objectApiName);
        if (targetType != null) {
            Schema.DescribeSObjectResult describeResult = targetType.getDescribe();
            Schema.DescribeFieldResult fieldResult = describeResult.fields.getMap().get(fieldApiName).getDescribe();
            List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
            for (Schema.PicklistEntry entry : picklistEntries) {
                values.add(entry.getLabel());
            }
        }
        return values;
    }


    @AuraEnabled(cacheable=true)
    public static String getLocalCurrency(Id countryId) {
        try {
            Country__c country = [
                SELECT Local_Currency__c
                FROM Country__c
                WHERE Id = :countryId
                LIMIT 1
            ];
            return country.Local_Currency__c;
        } catch (Exception e) {
            throw new AuraHandledException('Failed to get local currency: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> getCountryOptions() {
        List<Map<String, Object>> options = new List<Map<String, Object>>();

        try {
            // Query only countries that are referenced in Employer_Burden_Component__c
            Set<Id> countryIds = new Set<Id>();
            for (AggregateResult ar : [
                SELECT Country__c FROM Employer_Burden_Component__c WHERE Country__c != NULL AND Is_Active__c = TRUE GROUP BY Country__c
            ]) {
                countryIds.add((Id)ar.get('Country__c'));
            }

            // Now fetch those countries
            if (!countryIds.isEmpty()) {
                List<Country__c> countries = [
                    SELECT Id, Name
                    FROM Country__c
                    WHERE Id IN :countryIds
                    ORDER BY Name
                ];

                for (Country__c country : countries) {
                    Map<String, Object> option = new Map<String, Object>();
                    option.put('label', country.Name);
                    option.put('value', country.Id);
                    options.add(option);
                }
            }

        } catch (Exception e) {
            System.debug('Error fetching country options: ' + e.getMessage());
            throw new AuraHandledException('Error loading countries: ' + e.getMessage());
        }

        return options;
    }

    // Method to get sub-territories based on country
    @AuraEnabled(cacheable=true)
    public static List<Employer_Burden_Sub_Territory__c> getSubTerritoriesByCountry(String country) {
        // Implement SOQL query to fetch sub-territories linked to the country
        // Example: Assuming a lookup or text field `Country__c` on Employer_Burden_Sub_Territory__c
        return [SELECT Id, Name FROM Employer_Burden_Sub_Territory__c WHERE Country__c = :country ORDER BY Name];
    }

}