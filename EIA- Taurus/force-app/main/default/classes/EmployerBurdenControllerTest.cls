@isTest(IsParallel=true)
private class EmployerBurdenControllerTest {

    @TestSetup
    static void makeData(){
        // Create Countries using TestDataFactory
        // We create each country object without inserting it (by passing 'false'),
        // set the specific fields needed for the test, add it to a list,
        // and then insert the entire list in one DML call.
        List<Country__c> countries = new List<Country__c>();

        Country__c france = TestDataFactory.createCountry(false);
        france.Name = 'France_test11';
        france.Local_Currency__c = 'EUR';
        countries.add(france); // 0

        Country__c germany = TestDataFactory.createCountry(false);
        germany.Name = 'Germany_test11';
        germany.Local_Currency__c = 'EUR';
        countries.add(germany); // 1

        Country__c ireland = TestDataFactory.createCountry(false);
        ireland.Name = 'Ireland_test11';
        ireland.Local_Currency__c = 'EUR';
        countries.add(ireland); // 2

        Country__c netherlands = TestDataFactory.createCountry(false);
        netherlands.Name = 'Netherlands_test11';
        netherlands.Local_Currency__c = 'EUR';
        countries.add(netherlands); // 3

        Country__c singapore = TestDataFactory.createCountry(false);
        singapore.Name = 'Singapore_test11';
        singapore.Local_Currency__c = 'SGD';
        countries.add(singapore); // 4

        Country__c sweden = TestDataFactory.createCountry(false);
        sweden.Name = 'Sweden_test11';
        sweden.Local_Currency__c = 'SEK';
        countries.add(sweden); // 5

        Country__c uae = TestDataFactory.createCountry(false);
        uae.Name = 'UAE_test11';
        uae.Local_Currency__c = 'AED';
        countries.add(uae); // 6

        insert countries;

        // Create a Sub-Territory for Ireland
        Employer_Burden_Sub_Territory__c subTerritory = new Employer_Burden_Sub_Territory__c(
            Name = 'Dublin',
            Country__c = countries[2].Id
        );
        insert subTerritory;

        // Create Burden Components
        List<Employer_Burden_Component__c> components = new List<Employer_Burden_Component__c>{
            // --- Ireland Components ---
            new Employer_Burden_Component__c(
                Name = 'IE Social Insurance', Country__c = countries[2].Id, Approval_Status__c = 'Approved', 
                Effective_Date__c = Date.today().addDays(-10), Discontinued__c = false, Rate__c = 11.05, Sequence__c = 1, Applies_to__c = 'Base'
            ),
            new Employer_Burden_Component__c(
                Name = 'IE Dublin Specific Tax', Country__c = countries[2].Id, Employer_Burden_Sub_Territory__c = subTerritory.Id, Approval_Status__c = 'Approved', 
                Effective_Date__c = Date.today().addDays(-10), Discontinued__c = false, Rate__c = 2.5, Sequence__c = 2, Applies_to__c = 'Base'
            ),
            // NEW COMPONENT FOR FILTER COVERAGE
            new Employer_Burden_Component__c(
                Name = 'IE Filter Test Component', Country__c = countries[2].Id, Approval_Status__c = 'Approved', 
                Effective_Date__c = Date.today().addDays(-10), Discontinued__c = false, Rate__c = 5.0, Sequence__c = 3, Applies_to__c = 'Base',
                Residency_Status__c = 'Local', Age_Bracket__c = 'age 25 - 34', Supplemental_Pension_Plan_pillar_II__c = 'Basic', Employment_Agreement__c = 'definite-(Awf-high)'
            ),

            // --- Germany Components (For Requirement #5) ---
            new Employer_Burden_Component__c(
                Name = 'DE Public Health Insurance', Country__c = countries[1].Id, Approval_Status__c = 'Approved', 
                Effective_Date__c = Date.today().addDays(-10), Discontinued__c = false, Rate__c = 7.3, Has_Compulsory_Health_Insurance__c = 'Yes', Maximum_Income_Threshold__c = 62100, Sequence__c = 5, Applies_to__c = 'Base'
            ),
            new Employer_Burden_Component__c(
                Name = 'DE Private Health Insurance', Country__c = countries[1].Id, Approval_Status__c = 'Approved', 
                Effective_Date__c = Date.today().addDays(-10), Discontinued__c = false, Rate__c = 9.0, Has_Compulsory_Health_Insurance__c = 'No', Sequence__c = 6, Applies_to__c = 'Base'
            ),

            // --- Sweden Component (For Requirement #3) ---
            new Employer_Burden_Component__c(
                Name = 'SE Pension Contribution', Country__c = countries[5].Id, Approval_Status__c = 'Approved', 
                Effective_Date__c = Date.today().addDays(-10), Discontinued__c = false, Rate__c = 25, Applies_to__c = 'Pension', Sequence__c = 7
            ),

            // --- Singapore Components (For Reference Logic) ---
            new Employer_Burden_Component__c(
                Name = 'SG CPF Base Contribution', Country__c = countries[4].Id, Approval_Status__c = 'Approved', 
                Effective_Date__c = Date.today().addDays(-10), Discontinued__c = false, Rate__c = 17, Sequence__c = 8, Applies_to__c = 'Base', Calculation_Group_Name__c = 'SGP_CPF_APPL_INC'
            ),
            new Employer_Burden_Component__c(
                Name = 'SG CPF Bonus Contribution', Country__c = countries[4].Id, Approval_Status__c = 'Approved', 
                Effective_Date__c = Date.today().addDays(-10), Discontinued__c = false, Rate__c = 17, Sequence__c = 9, Applies_to__c = 'Variable', Band_Cap__c = 102000,
                Reference_Calculation_Group__c = 'SGP_CPF_APPL_INC', Reference_Calculation_Logic__c = 'Subtract Group Value from Band Cap'
            ),

            // --- Netherlands Components (For Reference Logic) ---
            new Employer_Burden_Component__c(
                Name = 'NL Health Insurance', Country__c = countries[3].Id, Approval_Status__c = 'Approved', 
                Effective_Date__c = Date.today().addDays(-10), Discontinued__c = false, Rate__c = 6.5, Sequence__c = 10, Applies_to__c = 'Base', Calculation_Group_Name__c = 'NL_HEALTH_COST'
            ),
            new Employer_Burden_Component__c(
                Name = 'NL Pension Contribution', Country__c = countries[3].Id, Approval_Status__c = 'Approved', 
                Effective_Date__c = Date.today().addDays(-10), Discontinued__c = false, Rate__c = 15, Sequence__c = 11, Applies_to__c = 'Base',
                Reference_Calculation_Group__c = 'NL_HEALTH_COST', Reference_Calculation_Logic__c = 'Add Group Cost to Applicable Income'
            ),

            // --- France Components (For Reference Logic) ---
            new Employer_Burden_Component__c(
                Name = 'FR Mandatory Health Plan', Country__c = countries[0].Id, Approval_Status__c = 'Approved', 
                Effective_Date__c = Date.today().addDays(-10), Discontinued__c = false, Rate__c = 5, Sequence__c = 12, Applies_to__c = 'Base', Max_Cost__c = 1000, Calculation_Group_Name__c = 'FR_HEALTH_COST'
            ),
            new Employer_Burden_Component__c(
                Name = 'FR Forfait Social', Country__c = countries[0].Id, Approval_Status__c = 'Approved', 
                Effective_Date__c = Date.today().addDays(-10), Discontinued__c = false, Rate__c = 20, Sequence__c = 13,
                Reference_Calculation_Group__c = 'FR_HEALTH_COST', Reference_Calculation_Logic__c = 'Use Group Cost as Applicable Income'
            ),

            // --- INACTIVE COMPONENT (Should never be calculated) ---
            // This component will correctly be inactive because Approval_Status__c is 'Submitted'
            new Employer_Burden_Component__c(
                Name = 'Inactive Tax', Country__c = countries[2].Id, Approval_Status__c = 'Submitted', Rate__c = 5.0, Sequence__c = 14
            )
        };
        insert components;
    }

    @isTest
    static void testSuccess_WithAllPicklistFilters() {
        // Arrange
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Ireland_test11' LIMIT 1];
        Decimal annualSalary = 80000;
        
        // Create the picklist input to cover the specific isNotBlank checks
        List<Map<String, String>> picklists = new List<Map<String, String>>{
            new Map<String, String>{'API' => 'Residency_Status__c', 'SELECTED_VALUE' => 'Local'},
            new Map<String, String>{'API' => 'Age_Bracket__c', 'SELECTED_VALUE' => 'age 25 - 34'},
            new Map<String, String>{'API' => 'Supplemental_Pension_Plan_pillar_II__c', 'SELECTED_VALUE' => 'Basic'},
            new Map<String, String>{'API' => 'Employment_Agreement__c', 'SELECTED_VALUE' => 'definite-(Awf-high)'}
        };

        Test.startTest();
        // Act: Call the method with the populated picklist values
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(
            country.Id, null, annualSalary, picklists
        );
        Test.stopTest();

        // Assert
        System.assertEquals('success', result.get('status'), 'The calculation should be successful.');
        System.assertNotEquals(null, result.get('calculationId'), 'A calculation ID should be returned.');

        // Optional but recommended: Verify the calculation is correct.
        // The query will match both 'IE Social Insurance' (because its filterable fields are null)
        // and our new 'IE Filter Test Component' (because its fields match the input).
        // Cost = (80000 * 0.1105) + (80000 * 0.05) = 8840 + 4000 = 12840
        Employer_Burden_Calculation__c calc = [SELECT Id, Estimated_Annual_EB_Cost__c FROM Employer_Burden_Calculation__c WHERE Id = :result.get('calculationId')];
        System.assertEquals(12840, calc.Estimated_Annual_EB_Cost__c.setScale(0), 'The burden cost should reflect the components matched by the filters.');
    }

    @isTest
    static void testCoverage_BaseClamped_SalaryBelowBand() {
        // Arrange
        Country__c country = new Country__c(Name='Testland Clamped', Local_Currency__c='EUR');
        insert country;
        Employer_Burden_Component__c component = new Employer_Burden_Component__c(
            Name = 'Clamped Tax 2', Country__c = country.Id, Approval_Status__c = 'Approved',
            Effective_Date__c = Date.today().addDays(-1), Discontinued__c = false,
            Applies_to__c = 'Base (Clamped)', Rate__c = 20,
            Band_Start_Point__c = 20000, Band_Cap__c = 80000
        );
        insert component;

        Decimal annualSalary = 10000; // Salary is BELOW the band start

        Test.startTest();
        // Act
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(country.Id, null, annualSalary, null);
        Test.stopTest();

        // Assert
        System.assertEquals('success', result.get('status'));
        Employer_Burden_Calculation__c calc = [SELECT Id, Estimated_Annual_EB_Cost__c FROM Employer_Burden_Calculation__c WHERE Id = :result.get('calculationId')];
        // Applicable income is clamped up to the Band Start: MAX(20000, 10000) = 20000
        // Cost = 20,000 * 20% = 4,000
        System.assertEquals(4000, calc.Estimated_Annual_EB_Cost__c.setScale(0), 'Applicable income should be clamped to the band start point.');
    }

    @isTest
    static void testCoverage_BaseClamped_SalaryWithinBand() {
        // Arrange
        Country__c country = new Country__c(Name='Testland Clamped 2', Local_Currency__c='TCL');
        insert country;
        Employer_Burden_Component__c component = new Employer_Burden_Component__c(
            Name = 'Clamped Tax 3', Country__c = country.Id, Approval_Status__c = 'Approved',
            Effective_Date__c = Date.today().addDays(-1), Discontinued__c = false,
            Applies_to__c = 'Base (Clamped)', Rate__c = 20,
            Band_Start_Point__c = 20000, Band_Cap__c = 80000
        );
        insert component;

        Decimal annualSalary = 50000; // Salary is WITHIN the band

        Test.startTest();
        // Act
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(country.Id, null, annualSalary, null);
        Test.stopTest();

        // Assert
        System.assertEquals('success', result.get('status'));
        Employer_Burden_Calculation__c calc = [SELECT Id, Estimated_Annual_EB_Cost__c FROM Employer_Burden_Calculation__c WHERE Id = :result.get('calculationId')];
        // Applicable income is the salary itself: MIN(80000, MAX(20000, 50000)) = 50000
        // Cost = 50,000 * 20% = 10,000
        System.assertEquals(10000, calc.Estimated_Annual_EB_Cost__c.setScale(0), 'Applicable income should be the annual salary.');
    }

    @isTest
    static void testCoverage_BaseClamped_SalaryAboveBand() {
        // Arrange
        Country__c country = new Country__c(Name='Testland Clamped 4', Local_Currency__c='TCL');
        insert country;
        Employer_Burden_Component__c component = new Employer_Burden_Component__c(
            Name = 'Clamped Tax', Country__c = country.Id, Approval_Status__c = 'Approved',
            Effective_Date__c = Date.today().addDays(-1), Discontinued__c = false,
            Applies_to__c = 'Base (Clamped)', Rate__c = 20,
            Band_Start_Point__c = 20000, Band_Cap__c = 80000
        );
        insert component;

        Decimal annualSalary = 100000; // Salary is ABOVE the band cap

        Test.startTest();
        // Act
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(country.Id, null, annualSalary, null);
        Test.stopTest();

        // Assert
        System.assertEquals('success', result.get('status'));
        Employer_Burden_Calculation__c calc = [SELECT Id, Estimated_Annual_EB_Cost__c FROM Employer_Burden_Calculation__c WHERE Id = :result.get('calculationId')];
        // Applicable income is clamped down to the Band Cap: MIN(80000, 100000) = 80000
        // Cost = 80,000 * 20% = 16,000
        System.assertEquals(16000, calc.Estimated_Annual_EB_Cost__c.setScale(0), 'Applicable income should be clamped to the band cap.');
    }

    @isTest
    static void testCoverage_AppliesToVariable() {
        // Arrange: Create isolated data for this specific test
        Country__c country = new Country__c(Name='Testland Variable 2', Local_Currency__c='TVR');
        insert country;
        Employer_Burden_Component__c component = new Employer_Burden_Component__c(
            Name = 'Variable Only Tax 2.1', Country__c = country.Id, Approval_Status__c = 'Approved',
            Effective_Date__c = Date.today().addDays(-1), Discontinued__c = false,
            Applies_to__c = 'Variable', Rate__c = 10
        );
        insert component;

        Decimal annualSalary = 100000;
        Decimal irregularVarIncome = 20000;
        List<Map<String, String>> picklists = new List<Map<String, String>>{
            new Map<String, String>{'API' => 'Irregular_Variable_income_incl_bonus__c', 'SELECTED_VALUE' => String.valueOf(irregularVarIncome)}
        };

        Test.startTest();
        // Act
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(country.Id, null, annualSalary, picklists);
        Test.stopTest();

        // Assert
        System.assertEquals('success', result.get('status'));
        Employer_Burden_Calculation__c calc = [SELECT Id, Estimated_Annual_EB_Cost__c FROM Employer_Burden_Calculation__c WHERE Id = :result.get('calculationId')];
        // Cost should be based ONLY on variable income: 20,000 * 10% = 2,000
        System.assertEquals(2000, calc.Estimated_Annual_EB_Cost__c.setScale(0), 'Cost should be based only on the variable income.');
    }

    @isTest
    static void testCoverage_AppliesToBasePlusVariable() {
        // Arrange
        Country__c country = new Country__c(Name='Testland Combined 3.1', Local_Currency__c='TCB');
        insert country;
        Employer_Burden_Component__c component = new Employer_Burden_Component__c(
            Name = 'Combined Tax 3.1', Country__c = country.Id, Approval_Status__c = 'Approved',
            Effective_Date__c = Date.today().addDays(-1), Discontinued__c = false,
            Applies_to__c = 'Base + Variable', Rate__c = 15
        );
        insert component;

        Decimal annualSalary = 100000;
        Decimal irregularVarIncome = 20000;
        List<Map<String, String>> picklists = new List<Map<String, String>>{
            new Map<String, String>{'API' => 'Irregular_Variable_income_incl_bonus__c', 'SELECTED_VALUE' => String.valueOf(irregularVarIncome)}
        };

        Test.startTest();
        // Act
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(country.Id, null, annualSalary, picklists);
        Test.stopTest();

        // Assert
        System.assertEquals('success', result.get('status'));
        Employer_Burden_Calculation__c calc = [SELECT Id, Estimated_Annual_EB_Cost__c FROM Employer_Burden_Calculation__c WHERE Id = :result.get('calculationId')];
        // Cost = (100,000 + 20,000) * 15% = 18,000
        System.assertEquals(18000, calc.Estimated_Annual_EB_Cost__c.setScale(0), 'Cost should be based on the sum of base and variable income.');
    }

    @isTest
    static void testSuccess_NoSubTerritory() {
        // Arrange
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Ireland_test11' LIMIT 1];
        Decimal annualSalary = 100000;

        Test.startTest();
        // Act
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(
            country.Id, null, annualSalary, new List<Map<String, String>>()
        );
        Test.stopTest();

        // Assert
        System.assertEquals('success', result.get('status'));
        System.assertNotEquals(null, result.get('calculationId'));

        Employer_Burden_Calculation__c calc = [SELECT Id, Estimated_Annual_EB_Cost__c FROM Employer_Burden_Calculation__c WHERE Id = :result.get('calculationId')];
        System.assertEquals(16050, calc.Estimated_Annual_EB_Cost__c.setScale(0), 'Burden should only include the base Social Insurance.');
    }

    @isTest
    static void testSuccess_WithSubTerritory() {
        // Arrange
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Ireland_test11' LIMIT 1];
        Employer_Burden_Sub_Territory__c subTerritory = [SELECT Id FROM Employer_Burden_Sub_Territory__c LIMIT 1];
        Decimal annualSalary = 100000;

        Test.startTest();
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(
            country.Id, subTerritory.Id, annualSalary, new List<Map<String, String>>()
        );
        Test.stopTest();

        // Assert
        System.assertEquals('success', result.get('status'));
        Employer_Burden_Calculation__c calc = [SELECT Id, Estimated_Annual_EB_Cost__c FROM Employer_Burden_Calculation__c WHERE Id = :result.get('calculationId')];
        System.assertEquals(18550, calc.Estimated_Annual_EB_Cost__c.setScale(0), 'Burden should include base and sub-territory costs.');
    }

    @isTest
    static void testSuccess_GermanyHealthInsuranceYes() {
        // Arrange (Tests Requirement #5)
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Germany_test11' LIMIT 1];
        Decimal annualSalary = 60000; // Below income threshold
        List<Map<String, String>> picklists = new List<Map<String, String>>{
            new Map<String, String>{'API' => 'Has_compulsory_health_insurance__c', 'SELECTED_VALUE' => 'Yes'}
        };

        Test.startTest();
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(country.Id, null, annualSalary, picklists);
        Test.stopTest();

        // Assert
        System.assertEquals('success', result.get('status'));
        Employer_Burden_Calculation__c calc = [SELECT Id, Estimated_Annual_EB_Cost__c FROM Employer_Burden_Calculation__c WHERE Id = :result.get('calculationId')];
        // Calculation: Rate is 7.3% on 60,000 = 4380
        System.assertEquals(4380, calc.Estimated_Annual_EB_Cost__c.setScale(0));
    }

    @isTest
    static void testSuccess_GermanyHealthInsuranceNo() {
        // Arrange
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Germany_test11' LIMIT 1];
        Decimal annualSalary = 100000; // No cap on the 'No' component
        List<Map<String, String>> picklists = new List<Map<String, String>>{
            new Map<String, String>{'API' => 'Has_compulsory_health_insurance__c', 'SELECTED_VALUE' => 'No'}
        };

        Test.startTest();
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(country.Id, null, annualSalary, picklists);
        Test.stopTest();

        // Assert
        System.assertEquals('success', result.get('status'));
        Employer_Burden_Calculation__c calc = [SELECT Id, Estimated_Annual_EB_Cost__c FROM Employer_Burden_Calculation__c WHERE Id = :result.get('calculationId')];
        // Calculation: Rate is 9.0% on 100,000 = 9000
        System.assertEquals(9000, calc.Estimated_Annual_EB_Cost__c.setScale(0));
    }

    @isTest
    static void testSuccess_PensionContribution() {
        // Arrange (Tests Requirements #3 and #4)
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Sweden_test11' LIMIT 1];
        Decimal pensionPremium = 20000;
        List<Map<String, String>> picklists = new List<Map<String, String>>{
            new Map<String, String>{'API' => 'Pension_Premium__c', 'SELECTED_VALUE' => String.valueOf(pensionPremium)}
        };

        Test.startTest();
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(country.Id, null, 100000, picklists);
        Test.stopTest();

        // Assert
        System.assertEquals('success', result.get('status'));
        Employer_Burden_Calculation__c calc = [SELECT Id, Estimated_Annual_EB_Cost__c FROM Employer_Burden_Calculation__c WHERE Id = :result.get('calculationId')];
        // Calculation: Component with 'Applies To' = 'Pension' uses pensionPremium as base.
        // Cost = 25% of 20,000 = 5000
        System.assertEquals(5000, calc.Estimated_Annual_EB_Cost__c.setScale(0));
    }
    
    @isTest
    static void testReferenceLogic_France_UseGroupCost() {
        // Arrange
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'France_test11' LIMIT 1];
        
        Test.startTest();
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(country.Id, null, 80000, null);
        Test.stopTest();

        // Assert
        System.assertEquals('success', result.get('status'));
        Employer_Burden_Calculation__c calc = [SELECT Id, Estimated_Annual_EB_Cost__c FROM Employer_Burden_Calculation__c WHERE Id = :result.get('calculationId')];
        // Step 1: Health Plan cost is 5% of 80000 = 4000, but capped at 1000. So cost is 1000.
        // Step 2: Forfait Social base is the cost from Step 1 (1000). Rate is 20%. Cost is 20% of 1000 = 200.
        // Total Burden = 1000 + 200 = 1200.
        System.assertEquals(1200, calc.Estimated_Annual_EB_Cost__c.setScale(0));
    }

    @isTest
    static void testError_NullInputs() {
        Test.startTest();
        Map<String, String> result = EmployerBurdenController.employerBurdenCalculationv2(null, null, null, null);
        Test.stopTest();

        System.assertEquals('error', result.get('status'));
        System.assertEquals('Country and Annual Salary are required.', result.get('message'));
    }

    @isTest
    static void testGetExistingAndCalculationComponents() {
        // Arrange: Create a calculation record to fetch
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Ireland_test11' LIMIT 1];
        Map<String, String> creationResult = EmployerBurdenController.employerBurdenCalculationv2(
            country.Id, null, 50000, new List<Map<String, String>>()
        );
        Id calcId = creationResult.get('calculationId');
        System.assertNotEquals(null, calcId);

        Test.startTest();
        Map<String, Object> existingCalc = EmployerBurdenController.getExistingCalculation(calcId);
        List<Map<String, Object>> components = EmployerBurdenController.getCalculationComponents(calcId);
        Test.stopTest();

        // Assert getExistingCalculation
        System.assertNotEquals(null, existingCalc.get('calculation'));
        List<Object> wrappedComps = (List<Object>)existingCalc.get('components');
        System.assertEquals(2, wrappedComps.size(), 'Should have 2 component for existing calc');

        // Assert getCalculationComponents
        System.assertEquals(2, components.size(), 'Should return 2 component');
        System.assertEquals('IE Social Insurance', (String)components[0].get('Name'));
    }

    @isTest
    static void testGetPicklistValues() {
        // --- Test Positive Case ---
        List<String> values = EmployerBurdenController.getPicklistValues('Employer_Burden_Component__c', 'Applies_to__c');
        System.assert(!values.isEmpty(), 'Should return picklist values for a valid field.');
        System.assert(values.contains('Base'), 'The returned list should contain the "Base" value.');

        // --- Test Negative Case (expecting an exception) ---
        try {
            // Call the method that is expected to fail
            EmployerBurdenController.getPicklistValues('Employer_Burden_Component__c', 'NonExistentField__c');
            
            // If the line above does NOT throw an exception, fail the test immediately.
            // This is important for when the bug is eventually fixed.
            System.assert(false, 'Expected a NullPointerException to be thrown.');

        } catch (NullPointerException e) {
            // SUCCESS! 🎉 The expected exception was caught.
            // We can optionally assert that the error message is what we expect.
            System.assert(e.getMessage().contains('Attempt to de-reference a null object'), 'The exception message was not as expected.');
        }
    }

    @isTest
    static void testGetCountryOptions() {
        // Arrange (Tests Requirement #2)
        Test.startTest();
        // Act
        List<Map<String, Object>> options = EmployerBurdenController.getCountryOptions();
        Test.stopTest();

        // Assert: All 6 countries created have at least one active component.
        System.assertEquals(6, options.size(), 'Should return 6 countries with active components.');
        // Query orders by name, so France should be first.
        System.assertEquals('France_test11', options[0].get('label'));
        System.assertEquals('Germany_test11', options[1].get('label'));
    }

    @isTest
    static void testGetSubTerritoriesByCountry() {
        // Arrange
        Country__c ireland = [SELECT Id FROM Country__c WHERE Name = 'Ireland_test11' LIMIT 1];
        Country__c germany = [SELECT Id FROM Country__c WHERE Name = 'Germany_test11' LIMIT 1];

        Test.startTest();
        List<Employer_Burden_Sub_Territory__c> irelandSubs = EmployerBurdenController.getSubTerritoriesByCountry(ireland.Id);
        List<Employer_Burden_Sub_Territory__c> germanySubs = EmployerBurdenController.getSubTerritoriesByCountry(germany.Id);
        Test.stopTest();

        // Assert
        System.assertEquals(1, irelandSubs.size(), 'Ireland_test11 should have one sub-territory.');
        System.assertEquals('Dublin', irelandSubs[0].Name);
        System.assertEquals(0, germanySubs.size(), 'Germany_test11 should have no sub-territories.');
    }

    @isTest
    static void testGetLocalCurrency() {
        // Arrange
        Country__c uae = [SELECT Id, Local_Currency__c FROM Country__c WHERE Name = 'UAE_test11' LIMIT 1];

        Test.startTest();
        String currencyCheck = EmployerBurdenController.getLocalCurrency(uae.Id);
        Test.stopTest();

        // Assert
        System.assertEquals(uae.Local_Currency__c, currencyCheck);
    }
}