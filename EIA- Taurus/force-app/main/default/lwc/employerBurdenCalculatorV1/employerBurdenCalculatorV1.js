import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getSubTerritories from '@salesforce/apex/EmployerBurdenController.getSubTerritories';
import getCountryOptions from '@salesforce/apex/EmployerBurdenController.getCountryOptions';
import getSubTerritoriesByCountry from '@salesforce/apex/EmployerBurdenController.getSubTerritoriesByCountry';
import getEmployerBurdenComponents from '@salesforce/apex/EmployerBurdenController.getEmployerBurdenComponents';
import getFieldsForCountry from '@salesforce/apex/EmployerBurdenController.getFieldsForCountry';
import getLocalCurrency from '@salesforce/apex/EmployerBurdenController.getLocalCurrency';
import getPicklistValues from '@salesforce/apex/EmployerBurdenController.getPicklistValues';

import calculateEmployerBurden from '@salesforce/apex/EmployerBurdenController.calculateEmployerBurden';


export default class EmployerBurdenCalculator extends LightningElement {
    @track selectedCountry = '';
    @track countryOptions = [];
    @track selectedSubTerritory = '';
    @track subTerritoryOptions = [];
    @track showSubTerritory = false;
    @track annualGrossSalary = 0; // Used for calculations and final display
    @track annualGrossSalaryInput = 0; // Bound to the input field
    @track selectedYear;
    @track employerBurdenComponents = [];
    @track filteredEmployerBurdenComponents = [];

@track processedBurdenDetails = []; // <--- SOLUTION: Declare the property
@track calculatedComponentBurden = 0; // Initialize it to 0
    @track totalCost = 0;
    @track totalEmployerBurdenOnTopOfSalary = 0;
    @track totalEmployerBurdenPercentage = 0;

    @track isGermany = false;
    @track isLoadingComponents = false;
    @track isCalculating = false;
    @track localCurrency = 'USD';
    @track dynamicFieldsToShow = [];
    @track calculationRecord = {};
    @track dynamicFieldData = [];

    @track options = [];
    @track selectedValue = '';
    @track error;

    objectApiName = 'Employer_Burden_Calculation__c';
    fieldApiName = 'Residency_Status__c';

    connectedCallback() {
        this.fetchCountryOptions();
        // Initialize annualGrossSalaryInput based on annualGrossSalary or default to 0
        this.annualGrossSalaryInput = this.annualGrossSalary || 0;
    }

    @wire(getPicklistValues, { objectApiName: '$objectApiName', fieldApiName: '$fieldApiName' })
    wiredPicklist({ error, data }) {
        if (data) {
            this.options = data.map(label => ({ label: label, value: label }));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.options = [];
        }
    }

processComponentsForDisplay() {
        const salary = parseFloat(this.annualGrossSalaryInput);
console.log('start first 1222 ::');
        // Clear details if inputs are invalid or no components are loaded
        
        /*
        if (isNaN(salary) || !this.selectedCountry || !this.employerBurdenComponents || this.employerBurdenComponents.length === 0) {
            this.processedBurdenDetails = [];
            return;
        }*/

        this.processedBurdenDetails = this.employerBurdenComponents.map(component => {
            let calculatedComponentBurden = 0;
            let displayPercentage = 0; // Decimal for 'percent' format (e.g., 0.05 for 5%)

            const rate = component.Rate__c != null ? parseFloat(component.Rate__c) : 0;
            const fixedAmount = component.Amount__c != null ? parseFloat(component.Amount__c) : 0;
            const minIncomeThreshold = component.Minimum_Income_Threshold__c != null ? parseFloat(component.Minimum_Income_Threshold__c) : 0;
            // Use null for max thresholds if not set, to avoid treating 0 as a cap when it means 'no cap'
            const maxIncomeThreshold = component.Maximum_Income_Threshold__c != null ? parseFloat(component.Maximum_Income_Threshold__c) : null;
            const maxCost = component.Max_Cost__c != null ? parseFloat(component.Max_Cost__c) : null;
            const amountType = component.Amount_Type__c;


            // Component applies only if salary meets or exceeds minimum income threshold
            if (salary >= minIncomeThreshold) {
                //calculatedComponentBurden = 14;
                //displayPercentage = 2;


                let incomeInBand = 0;
                let baseSalaryForComponent = salary;

                incomeInBand = salary - minIncomeThreshold;
                calculatedComponentBurden = (rate / 100) * incomeInBand;
                displayPercentage = rate / 100; // e.g., 0.05 for 5%

console.log('CALCULATED 1::' + calculatedComponentBurden);
console.log('CALCULATED 2::' + displayPercentage);
                /*
                if (amountType === 'Percentage') {
                    let baseSalaryForComponent = salary;
                    // Apply Maximum_Income_Threshold__c to the base salary for percentage calculation
                    if (maxIncomeThreshold !== null && salary > maxIncomeThreshold) {
                        baseSalaryForComponent = maxIncomeThreshold;
                    }
                    calculatedComponentBurden = (rate / 100) * baseSalaryForComponent;
                    displayPercentage = rate / 100; // Store as decimal, e.g., 0.05 for 5%
                } else if (amountType === 'Fixed') {
                    calculatedComponentBurden = fixedAmount;
                    // For fixed amounts, displayPercentage can be its effective rate against salary
                    // or use component.Rate__c if it's meaningful for fixed types.
                    // The template expects a 'Percentage' value.
                    if (rate > 0) { // If Rate__c is explicitly set for a fixed component
                        displayPercentage = rate / 100;
                    } else if (salary > 0) { // Fallback to effective percentage if rate is 0 or not set
                        displayPercentage = fixedAmount / salary;
                    }
                    // If salary is 0, displayPercentage will be 0 unless rate is > 0
                }*/




                // Apply Max_Cost__c (overall cap for this component's burden)
                if (maxCost !== null && calculatedComponentBurden > maxCost) {
                    calculatedComponentBurden = maxCost;
                }
            }
console.log('displayPercentage :16777:' + displayPercentage);
console.log('calculatedComponentBurden :16777:' + calculatedComponentBurden);
            return {
                Id: component.Id, // Ensure your raw components have an 'Id' field for the key
                Name: component.Name,
                TotalCost: calculatedComponentBurden,
                Percentage: displayPercentage, // Used by lightning-formatted-number with format-style="percent"
                Notes: component.Custom_Note__c
            };
        });
    }

    calculateAndDisplayBurden() {
        this.userMessage = ''; // Clear previous messages
        this.error = undefined; // Clear previous errors

        if (!this.selectedCountry) {
            this.userMessage = "Please select a country before calculating.";
            this.tableData = [];
            this.calculationPerformed = true; // Considered an attempt
            return;
        }

        const annualSalNum = parseFloat(this._annualSalary);
        if (isNaN(annualSalNum) || annualSalNum <= 0) {
            this.userMessage = "Please enter a valid annual salary before calculating.";
            this.tableData = [];
            this.calculationPerformed = true;
            return;
        }

        if (!this.rawComponents || this.rawComponents.length === 0) {
            // This message will be set by updateDisplayMessage if rawComponents is empty after selection
            this.tableData = [];
            this.calculationPerformed = true;
            this.updateDisplayMessage(); // Update message based on this state
            return;
        }

        this.tableData = this.rawComponents.map(component => {
            const minThreshold = component.Minimum_Income_Threshold__c != null ? parseFloat(component.Minimum_Income_Threshold__c) : 0;
            const componentMaxIncomeThreshold = component.Maximum_Income_Threshold__c != null ? parseFloat(component.Maximum_Income_Threshold__c) : null;
            const effectiveMaxThresholdForCalc = componentMaxIncomeThreshold != null ? componentMaxIncomeThreshold : annualSalNum;
            let applicableSalary = Math.min(annualSalNum, effectiveMaxThresholdForCalc) - minThreshold;
            applicableSalary = Math.max(0, applicableSalary);

            let calculatedTotalCost = 0;
            const rate = component.Rate__c != null ? parseFloat(component.Rate__c) : 0;

            if (applicableSalary > 0 && rate > 0) {
                calculatedTotalCost = applicableSalary * rate;
                if (component.Max_Cost__c != null) {
                    const maxCost = parseFloat(component.Max_Cost__c);
                    if (calculatedTotalCost > maxCost) {
                        calculatedTotalCost = maxCost;
                    }
                }
            }
            return {
                Id: component.Id,
                Name: component.Name,
                TotalCost: calculatedTotalCost,
                Percentage: rate,
                Notes: component.Custom_Note__c
            };
        });
        this.calculationPerformed = true;
        this.updateDisplayMessage(); // Update message based on calculation results
    }


    fetchCountryOptions() {
        getCountryOptions()
            .then(result => {
                this.countryOptions = result;
            })
            .catch(error => {
                this.showToast('Error loading countries', error.body?.message || 'Unknown error', 'error');
            });
    }

    @api
    setFieldsAndData(fields, record) {
        this.dynamicFieldsToShow = fields;
        this.calculationRecord = record;
        this.dynamicFieldData = fields.map(field => ({
            name: field,
            value: record[field] || ''
        }));
    }

    handleInputChange(event) {
        const fieldName = event.target.dataset.field;
        const value = event.target.value;
        this.calculationRecord[fieldName] = value;
        const fieldToUpdate = this.dynamicFieldData.find(f => f.name === fieldName);
        if (fieldToUpdate) {
            fieldToUpdate.value = value;
        }
    }

    getFieldValue(fieldName) {
        return this.calculationRecord?.[fieldName] || '';
    }

    handleCountryChange(event) {
        this.selectedCountry = event.detail.value;
        this.selectedSubTerritory = '';
        this.subTerritoryOptions = [];
        this.showSubTerritory = true;
        this.employerBurdenComponents = [];
        this.filteredEmployerBurdenComponents = [];
        this.resetTotals();

        if (this.selectedCountry) {
            this.fetchSubTerritories();
            this.fetchLocalCurrency();
            this.fetchDynamicFields();
        } else {
            this.showSubTerritory = false;
        }
    }

    get formattedEmployerBurdenPercentage() {
        return this.totalEmployerBurdenPercentage;
    }

    fetchLocalCurrency() {
        getLocalCurrency({ countryId: this.selectedCountry })
            .then(result => {
                this.localCurrency = result || 'USD';
            })
            .catch(error => {
                console.error('Error fetching local currency:', error);
                this.localCurrency = 'USD';
            });
    }

    fetchDynamicFields() {
        getFieldsForCountry({ countryName: this.selectedCountry })
            .then(fields => {
                this.dynamicFieldsToShow = fields;
                this.calculationRecord = {};
                this.dynamicFieldData = (fields || []).map(field => ({
                    name: field,
                    value: ''
                }));
            })
            .catch(error => {
                console.error('Error fetching fields for country:', error);
                this.dynamicFieldsToShow = [];
                this.dynamicFieldData = [];
            });
    }

    fetchSubTerritories() {
        getSubTerritoriesByCountry({ country: this.selectedCountry })
            .then(result => {
                this.subTerritoryOptions = result.map(item => ({
                    label: item.Name,
                    value: item.Name
                }));
                if (this.subTerritoryOptions.length === 0) {
                    this.showSubTerritory = false;
                    this.fetchEmployerBurdenData();
                } else {
                    this.showSubTerritory = true;
                }
            })
            .catch(error => {
                const errorMessage = error.body?.message || error.message || 'Unknown error';
                this.showToast('Error loading sub-territories', errorMessage, 'error');
                this.showSubTerritory = false;
            });
    }

    handleChange(event) {
        this.selectedValue = event.detail.value;
    }

    handleSubTerritoryChange(event) {
        this.selectedSubTerritory = event.detail.value;
        this.employerBurdenComponents = [];
        this.filteredEmployerBurdenComponents = [];
        this.resetTotals();
        if (this.selectedSubTerritory || (this.selectedCountry && !this.showSubTerritory)) {
            this.fetchEmployerBurdenData();
        }
    }

    // Updated handler for the Annual Gross Salary lightning-input
    handleAnnualSalaryInputChange(event) {
        const salaryValue = parseFloat(event.detail.value);
        this.annualGrossSalaryInput = isNaN(salaryValue) ? 0 : salaryValue;
        
        this.annualGrossSalary = this.annualGrossSalaryInput; // Update annualGrossSalary for calculations

        //this.filterAndCalculateBurdens(); // Recalculate on salary change
    }

    handleYearChange(event) {
        this.selectedYear = parseInt(event.detail.value, 10);
        this.fetchEmployerBurdenData();
    }

    fetchEmployerBurdenData() {
        if (!this.selectedCountry) {
            this.resetAndClearComponents();
            return;
        }

        this.isLoadingComponents = true;
        getEmployerBurdenComponents({
            country: this.selectedCountry,
            subTerritory: this.selectedSubTerritory
        })
        .then(result => {
            this.employerBurdenComponents = result || [];
            this.filterAndCalculateBurdens();
        })
        .catch(error => {
            const errorMessage = error.body?.message || error.message || 'Unknown error';
            this.showToast('Error loading components', errorMessage, 'error');
            this.resetAndClearComponents();
        })
        .finally(() => {
            this.isLoadingComponents = false;
        });
    }
    
    filterAndCalculateBurdens() {
        // No filtering; include all components
        this.filteredEmployerBurdenComponents = this.employerBurdenComponents;

        this.calculateTotals();
    }


    calculateTotals() {

        const salary = parseFloat(this.annualGrossSalary) || 0; // Ensure this uses the correct property

        let totalBurden = 0;

        if (salary <= 0) {
            console.log('Salary is zero or less. Resetting totals and returning.');
            this.resetTotals();
            // Also clear filtered components as they are salary-dependent
            this.filteredEmployerBurdenComponents = []; 
            return;
        }
        
        // Re-filter components based on the *current* salary before calculating totals
        // This is important if calculateTotals is called from places other than directly after salary input change
        /*this.filteredEmployerBurdenComponents = this.employerBurdenComponents.filter(component => {
            const minThreshold = parseFloat(component.Minimum_Income_Threshold__c);
            const maxThreshold = parseFloat(component.Maximum_Income_Threshold__c);
            let componentApplies = true;
            if (!isNaN(minThreshold) && minThreshold > 0 && salary < minThreshold) {
                componentApplies = false;
            }
            // If maxThreshold is defined (not NaN and > 0) and salary is above it, component doesn't apply
            if (componentApplies && !isNaN(maxThreshold) && maxThreshold > 0 && salary > maxThreshold) {
                 componentApplies = false;
            }
            return componentApplies;
        });*/
        this.filteredEmployerBurdenComponents = this.employerBurdenComponents;

        console.log('Filtered components for calculation:', JSON.parse(JSON.stringify(this.filteredEmployerBurdenComponents)));



        

        this.filteredEmployerBurdenComponents.forEach(component => {
            const amountType = component?.Amount_Type__c; //e.g. Percentage, Fixed
            const rate = parseFloat(component?.Rate__c) || 0; // For Percentage type
            const fixedAmount = parseFloat(component?.Amount__c) || 0; // For Fixed type or could be a base for percentage
            const maxCost = parseFloat(component?.Max_Cost__c); // Max cap for this component's burden

            let calculatedComponentBurden = 0;

            if (amountType === 'Percentage') {
                // Use salary as the base for percentage calculation
                // respecting Maximum_Income_Threshold__c if defined for this component
                let baseSalaryForComponent = salary;
                const maxIncomeThreshold = parseFloat(component.Maximum_Income_Threshold__c);
                if (!isNaN(maxIncomeThreshold) && maxIncomeThreshold > 0 && salary > maxIncomeThreshold) {
                    baseSalaryForComponent = maxIncomeThreshold; // Cap the salary base at the component's max income
                }
                calculatedComponentBurden = (rate / 100) * baseSalaryForComponent;
                console.log(`  Component: ${component.Name}, Type: Percentage, Rate: ${rate}%, Base Salary for Calc: ${baseSalaryForComponent.toFixed(2)}, Calculated: ${calculatedComponentBurden.toFixed(2)}`);

            } else if (amountType === 'Fixed') {
                calculatedComponentBurden = fixedAmount;
                 console.log(`  Component: ${component.Name}, Type: Fixed, Amount: ${fixedAmount.toFixed(2)}`);
            }
            // Apply Max_Cost__c if defined and burden exceeds it
            if (!isNaN(maxCost) && maxCost > 0 && calculatedComponentBurden > maxCost) {
                console.log(`    Max_Cost__c (${maxCost.toFixed(2)}) applied. Original: ${calculatedComponentBurden.toFixed(2)}`);
                calculatedComponentBurden = maxCost;
            }
            totalBurden += calculatedComponentBurden;
        });

        console.log('Total burden calculated:', totalBurden.toFixed(2));

        this.totalEmployerBurdenOnTopOfSalary = totalBurden;
        this.totalCost = salary + totalBurden;
        // Ensure no division by zero if salary is 0, though handled above
        this.totalEmployerBurdenPercentage = salary > 0 ? (totalBurden / salary) : 0;


        console.log('--- Calculation Results ---');
    }

    resetTotals() {
        this.totalCost = 0;
        this.totalEmployerBurdenOnTopOfSalary = 0;
        this.totalEmployerBurdenPercentage = 0;
    }
    
    resetAndClearComponents() {
        this.employerBurdenComponents = [];
        this.filteredEmployerBurdenComponents = [];
        this.resetTotals();
    }

    //this runs the calculate button
    handleCalculateClick() {

//this is not working yet
//calculateAndDisplayBurden();


this.processComponentsForDisplay();

        //this.filterAndCalculateBurdens();
        // Collect dynamic picklist values into a key-value map
        const burdenComponents = {};

/*
        // Validate inputs
        if (!this.annualSalary || !this.subTerritory) {
            console.error('Missing salary or sub-territory');
            return;
        }*/
        calculateEmployerBurden({
            country: this.selectedCountry,
            subTerritory: this.selectedSubTerritory,
            annualSalary: this.annualGrossSalaryInput
        })
        .then(result => {
            console.log('Calculation result:', result);

            // Set values from Apex result
            const burdenAdditional = parseFloat(result.burdenAdditional);
            const totalEmployerBurden = parseFloat(result.totalEmployerBurden);
            const burdenPercentage = parseFloat(result.burdenPercentage);
console.log('burdenPercentage:', burdenPercentage);

console.log('result.burdenPercentage:', result.burdenPercentage);

result.burdenPercentage
//this.annualGrossSalary = this.annualGrossSalaryInput;
this.totalCost = totalEmployerBurden;
this.annualGrossSalary = totalEmployerBurden;
            this.totalEmployerBurdenOnTopOfSalary = burdenAdditional; //working
            //this.formattedEmployerBurdenPercentage = burdenPercentage / 100; // convert to 0.x for percent formatting

    this.totalEmployerBurdenPercentage = burdenPercentage / 10;

//this.formattedEmployerBurdenPercentage = burdenPercentage;

//console.log('formattedEmployerBurdenPercentage:', this.formattedEmployerBurdenPercentage);
console.log('totalEmployerBurdenPercentage:', this.totalEmployerBurdenPercentage);
        })
        .catch(error => {
            console.error('Error during calculation:', error);
        });
    }

    handleSaveClick() {
        this.filterAndCalculateBurdens(); // Ensure calculations are current

        const allValid = [...this.template.querySelectorAll('lightning-input, lightning-combobox')]
            .reduce((validSoFar, inputCmp) => {
                inputCmp.reportValidity(); 
                return validSoFar && inputCmp.checkValidity();
            }, true);

        if (allValid) {
            this.isCalculating = true; 

            const calculationData = {
                Country__c: this.selectedCountry,
                Sub_Territory__c: this.selectedSubTerritory,
                Annual_Gross_Salary__c: this.annualGrossSalary, // Use the definitive annualGrossSalary
                Total_Cost__c: this.totalCost,
                Total_Employer_Burden_Amount__c: this.totalEmployerBurdenOnTopOfSalary,
                Total_Burden_Percentage__c: this.totalEmployerBurdenPercentage, 
                Burden_Components_Summary__c: JSON.stringify(
                    this.filteredEmployerBurdenComponents.map(c => ({
                        name: c.Name, 
                        rate: c.Rate__c,
                        minThreshold: c.Minimum_Income_Threshold__c,
                        maxThreshold: c.Maximum_Income_Threshold__c,
                        // Add calculated burden for this component if available/needed
                    }))
                )
            };
            
            for (const key in this.calculationRecord) {
                if (Object.hasOwnProperty.call(this.calculationRecord, key) && !calculationData.hasOwnProperty(key)) {
                    calculationData[key] = this.calculationRecord[key];
                }
            }

            console.log('Data to save:', JSON.parse(JSON.stringify(calculationData)));

            // Actual save logic (Apex call) would go here
            // For example:
            // saveCalculation({ calculationData: calculationData })
            // .then(...)
            // .catch(...)
            // .finally(() => { this.isCalculating = false; });

            this.showToast('Save Action', 'Data prepared. Actual save via Apex is not implemented in this snippet.', 'info');
            this.isCalculating = false; 
        } else {
            this.showToast('Validation Error', 'Please ensure all required fields are filled correctly.', 'warning');
            this.isCalculating = false; 
        }
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({ title, message, variant });
        this.dispatchEvent(event);
    }
}