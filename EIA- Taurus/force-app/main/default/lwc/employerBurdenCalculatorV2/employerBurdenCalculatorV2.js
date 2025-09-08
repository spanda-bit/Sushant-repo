import { LightningElement, track, wire, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getCountryOptions from '@salesforce/apex/EmployerBurdenController.getCountryOptions';
import getExistingCalculation from '@salesforce/apex/EmployerBurdenController.getExistingCalculation';
import getExistingCalculationComponents from '@salesforce/apex/EmployerBurdenController.getExistingCalculationComponents';
import calculateEmployerBurden from '@salesforce/apex/EmployerBurdenController.employerBurdenCalculationv3';

const columns = [
    { label: 'Name', fieldName: 'Name', type: 'text', 
        cellAttributes: {
            class: {
                fieldName: 'includedInTotalClass'
            }
        }
    },
    { label: 'Total Cost', fieldName: 'Cost__c', type: 'currency', 
        cellAttributes: {
            class: {
                fieldName: 'includedInTotalClass'
            }
        }
    },
    { label: 'Percentage', fieldName: 'of_Annual_Income__c', type: 'percent',
        typeAttributes: {
            step: '0.01',
            minimumFractionDigits: '2'
        },
        cellAttributes: {
            class: {
                fieldName: 'includedInTotalClass'
            }
        }
    },
    { label: 'Notes', fieldName: 'Note__c', type: 'text', wrapText:true,
        cellAttributes: {
            class: {
                fieldName: 'includedInTotalClass'
            }
        }
     },
];

export default class EmployerBurdenCalculatorV2 extends LightningElement {
    @api recordId;
    selectedCountry = '';
    selectedCountryOption;
    selectedSubTerritory='';
    localCurrency;

    @track countryOptions = [];
    @track subTerritoryOptions = [];
    @track hasSubTerritories = false;

    existingCalculation;

    totalCost = 0;
    totalEmployerBurdenOnTopOfSalary = 0;
    totalEmployerBurdenPercentage = 0;
    isLoading = true;

    @track selectedFormFields = [];
    @track requiredFormFields = [];
    @track generatedCalculationComponents;
    columns = columns;
    
    
    connectedCallback() { 
        if (this.recordId) {
            this.loadExistingCalculation(this.recordId)
        }
        setTimeout(() => {
                const warningCmp = this.template.querySelector('c-floating-warning');
                if (warningCmp) {

                    // The title for the modal header
                    const modalTitle = 'GP-INTERNAL GUIDE TO USE THIS ESTIMATOR';

                    // Use backticks (`) to build the HTML string. This gives you full control.
                    const modalHtmlContent = `
                          <h3 class="slds-text-heading_small slds-m-bottom_small">GP-INTERNAL GUIDE TO USE THIS ESTIMATOR:</h3>
                          <p>This simulator estimates the employer burden % that applies for a professional in this particular country, at particular salary levels. It also illustrates the maximum rate which is referenced in NEW COUNTRY ADDENDUMS. This is an estimate. Factors change over time, so this estimator CANNOT be used to explain employer burden % that were quoted in older country addendums. Care needs to be taken not to use new information contained herein to justify costs and rates applicable in the past.</p>
                          <p class="slds-m-top_medium">This is an internal estimate for illustrative purposes only and should not be and will not form a part of any proposal. <strong style="color: #ffadad;">DO NOT</strong> share a complete screenshot with a client or anyone else outside GP.</p>
                          
                          <p class="slds-m-top_medium">Use it to explain the total employer burden charge to a client. These are talking points, they are not meant to be taken line by line and compared to competitor cost quotations. All these are actual cost factors we incur, and bill, and we do not need to justify them as if they were prices / fees. GP can never agree to NOT charge these, or charge less for a particular client.</p>
                          
                          <p class="slds-m-top_medium">The country addendum rate quotes the maximum possible rate. It will therefore very likely be higher than the actual % billed to a professional.</p>
                          
                          <p class="slds-m-top_medium">If you encounter an error or outdated information please utilize the <b> #salesforce-cpq-docusign-questions </b> channel for support.</p>
                      `;
                    warningCmp.show(modalTitle, modalHtmlContent);
                }
            }, 0);
    }

    @wire(getCountryOptions)
    processCountryOptions(result){
        // uncomment below to see the list of returned country results
        // console.log(JSON.parse(JSON.stringify(result)))
        if(result.data){
            this.countryOptions = result.data;
            this.isLoading = false;
        }
        else if(result.error){
            this.showToast(
                'Error', 
                'Error loading countries: ' + result.error.body.message, 
                'error'
            );
            console.error('Error loading countries', result.error);
            this.isLoading = false;
        }
    }
    
    async loadExistingCalculation(recordId) {
        try {
            this.existingCalculation = await getExistingCalculation({calculationId: recordId});
            const comps = await getExistingCalculationComponents({calculationId: recordId});
            
            if (this.existingCalculation) {
                this.selectedCountry = this.existingCalculation.Country__c;
                this.selectedSubTerritory = this.existingCalculation.Employer_Burden_Sub_Territory__c;
                this.setCountryOptionAndValues();
                this.setCalculationComponentsAndCalcuateTotals(this.existingCalculation, comps);
                this.isLoading = false;
                
            }
        } catch (error) {
            this.isLoading = false;
            this.showToast(
                'Error',
                'Error loading saved calculation: ' + (error.body?.message || error.message),
                'error'
            );
            console.error('Error loading saved calculation', error);
        }
    }

    handleCountryChange(event) {
        this.selectedCountry = event.detail.value;
        //clear form fields & any existing results
        this.selectedFormFields = [];
        this.requiredFormFields = [];
        this.existingCalculation = null;
        this.selectedSubTerritory = '';
        this.generatedCalculationComponents = null;
        // select option and populate values
        this.setCountryOptionAndValues();
    }

    setCountryOptionAndValues(){
        // find selected country
        this.selectedCountryOption = this.countryOptions.find(opt => opt.value === this.selectedCountry);
        // set variables from country
        this.selectedCountryLabel = this.selectedCountryOption ? this.selectedCountryOption.label : '';
        this.localCurrency = this.selectedCountryOption ? this.selectedCountryOption.localCurrency : ''
        let colIndex = this.columns.findIndex(obj => obj.fieldName == 'Cost__c');
        this.columns[colIndex].typeAttributes = {
            currencyCode: this.localCurrency,
            step: '0.001'
        }
        this.hasSubTerritories = this.selectedCountryOption ? this.selectedCountryOption.hasSubTerritories : '';
        this.subTerritoryOptions = this.selectedCountryOption && this.hasSubTerritories ? this.selectedCountryOption.subTerritories.map(item =>{
            return{
                label: item.Name,
                value: item.Id
            }
        }) : '';
        if(this.selectedCountryOption){
            this.selectedFormFields = JSON.parse(JSON.stringify(this.selectedCountryOption.formFields));
            this.selectedFormFields.forEach(item =>{
                item.value = this.existingCalculation ? this.existingCalculation[item.apiName].toString() : ""
            })
        }
        else{
            this.selectedFormFields = [];
        }
        this.requiredFormFields = this.selectedCountryOption ? this.selectedCountryOption.requiredFields : [];
    }

    handleSubTerritoryChange(event){
        this.selectedSubTerritory = event.detail.value;
    }
    
    handleSubmit(event){
        //prevent default, extract fields
        event.preventDefault();       
        const fields = event.detail.fields;
        // data manipulation - setting country & sub-territory from separate input, preventing null values
        fields.Country__c = this.selectedCountry;
        if(this.selectedSubTerritory != null & this.selectedSubTerritory != ''){
            fields.Employer_Burden_Sub_Territory__c  = this.selectedSubTerritory;
        }
        this.selectedFormFields.forEach(item =>{
            if(item.type == "DOUBLE"){
                fields[item.apiName] = fields[item.apiName] == null || fields[item.apiName] == '' ? "0" : fields[item.apiName];
            }
        })
        // uncomment below to see the calculcation object before validation
        // console.log(JSON.parse(JSON.stringify(fields)));

        // validating input
        let passedValidation = true;
        this.requiredFormFields.forEach(requiredFieldName => {
            if(!fields[requiredFieldName]){
                passedValidation = false;
                this.showToast(
                    'Error', 
                    'A required field is missing, please enter a value for: '+requiredFieldName, 
                    'error'
                );
            }
        });
        // start calculation
        if(passedValidation){
            this.isLoading = true;
            calculateEmployerBurden({formFieldsJSON: JSON.stringify(fields), countryName: this.selectedCountryLabel})
            .then(result => {
                this.setCalculationComponentsAndCalcuateTotals(fields, result);
                this.isLoading = false;
            })
            .catch(error => {
                this.isLoading = false;
                console.error('Error calculating results', error);
                this.showToast(
                    'Error',
                    'Error during calculation: ' + (error.body?.message || error.message),
                    'error'
                );
            }); 
        }
    }

    setCalculationComponentsAndCalcuateTotals(calculation, components){
        this.generatedCalculationComponents = components.map((record) =>{
            let includedInTotalClass = record.Included_in_Total__c === false ? 'slds-text-color_weak' : '';
            return {...record, includedInTotalClass: includedInTotalClass}
        });
        console.log(JSON.parse(JSON.stringify(this.generatedCalculationComponents)));
        //this.generatedCalculationComponents = components;
        // reset values
        this.resetCalculationResults();

        // totals calculations
        this.generatedCalculationComponents.forEach(comp =>{
            this.totalEmployerBurdenOnTopOfSalary += comp.Cost__c;
        });
        this.totalCost = this.totalEmployerBurdenOnTopOfSalary + parseFloat(calculation.Annual_Income__c) + (calculation.Irregular_Variable_income_incl_bonus__c != null ? parseFloat(calculation.Irregular_Variable_income_incl_bonus__c) : 0) + (calculation.Pension_Premium__c != null ? parseFloat(calculation.Pension_Premium__c) : 0);
        this.totalEmployerBurdenPercentage = this.totalEmployerBurdenOnTopOfSalary / parseFloat(calculation.Annual_Income__c);
    }
    
    resetCalculationResults() {
        this.totalCost = 0;
        this.totalEmployerBurdenOnTopOfSalary = 0;
        this.totalEmployerBurdenPercentage = 0;
    }
    
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    } 
}