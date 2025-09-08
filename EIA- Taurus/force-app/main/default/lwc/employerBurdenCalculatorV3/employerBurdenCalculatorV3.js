import { LightningElement, track, wire, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from "lightning/navigation";
import getCountryOptions from '@salesforce/apex/EmployerBurdenControllerV2.getCountryOptions';
import getExistingCalculation from '@salesforce/apex/EmployerBurdenControllerV2.getExistingCalculation';
import getExistingCalculationComponents from '@salesforce/apex/EmployerBurdenControllerV2.getExistingCalculationComponents';
import calculateEmployerBurden from '@salesforce/apex/EmployerBurdenControllerV2.employerBurdenCalculationv3';

const columns = [
    { label: 'Name', fieldName: 'Name', type: 'text' },
    { label: 'Total Cost', fieldName: 'Cost__c', type: 'currency'},
    { label: 'Percentage', fieldName: 'of_Annual_Income__c', type: 'percent',
        typeAttributes: {
            step: '0.01',
            minimumFractionDigits: '2'
        }},
    { label: 'Notes', fieldName: 'Note__c', type: 'text' },
];

export default class EmployerBurdenCalculatorV3 extends NavigationMixin(LightningElement) {
    @api recordId;
    selectedCountry = '';
    selectedCountryOption;
    @track selectedSubTerritory='';
    localCurrency;

    @track countryOptions = [];
    @track subTerritoryOptions = [];
    @track hasSubTerritories = false;

    existingCalculation;

    totalCost = 0;
    totalEmployerBurdenOnTopOfSalary = 0;
    totalEmployerBurdenPercentage = 0;
    isCalculating = true;

    @track selectedFormFields = [];
    @track requiredFormFields = [];
    @track generatedCalculationComponents;
    columns = columns;
    
    
    connectedCallback() { 
        if (this.recordId) {
            this.loadExistingCalculation(this.recordId)
        }
    }

    @wire(getCountryOptions)
    processCountryOptions(result){
        console.log(JSON.parse(JSON.stringify(result)))
        if(result.data){
            this.countryOptions = result.data;
            console.log(JSON.parse(JSON.stringify(this.countryOptions)));
            this.isCalculating = false;
        }
        else if(result.error){
            this.showToast('Error', 'Error loading countries: ' + result.error.body.message, 'error');
            console.error('Error loading countries', result.error);
            this.isCalculating = false;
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
                this.isCalculating = false;
            }
        } catch (error) {
            this.isCalculating = false;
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
        this.existingCalculation = null;
        this.selectedSubTerritory = '';
        //clear form fields
        this.selectedFormFields = [];
        this.requiredFormFields = [];
        // select option and populate values
        this.setCountryOptionAndValues();
    }

    setCountryOptionAndValues(){
        // find selected country
        const selectedOption = this.countryOptions.find(opt => opt.value === this.selectedCountry);
        console.log(selectedOption);
        this.selectedCountryOption = selectedOption;
        // set variables from country
        this.selectedCountryLabel = selectedOption ? selectedOption.label : '';
        this.localCurrency = selectedOption ? selectedOption.localCurrency : ''
        let colIndex = this.columns.findIndex(obj => obj.fieldName == 'Cost__c');
        this.columns[colIndex].typeAttributes = {
            currencyCode: this.localCurrency,
            step: '0.001'
        }
        this.hasSubTerritories = selectedOption ? selectedOption.hasSubTerritories : '';
        this.subTerritoryOptions = selectedOption && this.hasSubTerritories ? selectedOption.subTerritories.map(item =>{
            return{
                label: item.Name,
                value: item.Id
            }
        }) : '';
        if(selectedOption){
            this.selectedFormFields = selectedOption.formFields;
            this.selectedFormFields.forEach(item =>{
                item.value = this.existingCalculation ? this.existingCalculation[item.apiName].toString() : ""
            })
        }
        else{
            this.selectedFormFields = [];
        }
        this.requiredFormFields = selectedOption ? selectedOption.requiredFields : [];
    }

    handleSubTerritoryChange(event){
        this.selectedSubTerritory = event.detail.value;
    }
    
    handleSubmit(event){
        //prevent default, extract fields
        event.preventDefault();       
        const fields = event.detail.fields;
        // data manipulation - setting country, preventing null values
        fields.Country__c = this.selectedCountry;
        if(this.selectedSubTerritory != null & this.selectedSubTerritory != ''){
            fields.Employer_Burden_Sub_Territory__c  = this.selectedSubTerritory;
        }
        this.selectedFormFields.forEach(item =>{
            if(item.type == "DOUBLE"){
                fields[item.apiName] = fields[item.apiName] == null || fields[item.apiName] == '' ? "0" : fields[item.apiName];
            }
        })
        console.log(JSON.stringify(fields));
        console.log(JSON.parse(JSON.stringify(fields)));
        // validating input
        let passedValidation = true;
        this.requiredFormFields.forEach(requiredFieldName => {
            if(!fields[requiredFieldName]){
                passedValidation = false;
                this.showToast('Error', 'A required field is missing, please enter a value for: '+requiredFieldName, 'error');
            }
        });
        // start calculation
        if(passedValidation){
            this.isCalculating = true;
            calculateEmployerBurden({formFieldsJSON: JSON.stringify(fields), countryName: this.selectedCountryOption.label})
            .then(result => {
                this.setCalculationComponentsAndCalcuateTotals(fields, result);
                this.isCalculating = false;
                //this.navigateToRecordPage(result[0].Employer_Burden_Calculation__c);
            })
            .catch(error => {
                this.isCalculating = false;
                console.log(error);
                this.error = error;
            }); 
        }
    }

    setCalculationComponentsAndCalcuateTotals(calculation, components){
        this.generatedCalculationComponents = components;
        // totals calculations
        // reset values
        this.resetCalculationResults();
        this.generatedCalculationComponents.forEach(comp =>{
            this.totalEmployerBurdenOnTopOfSalary += comp.Cost__c;
        })
        //parseInt(
        this.totalCost = this.totalEmployerBurdenOnTopOfSalary + calculation.Annual_Income__c + calculation.Irregular_Variable_income_incl_bonus__c + calculation.Pension_Premium__c;
        this.totalEmployerBurdenPercentage = this.totalEmployerBurdenOnTopOfSalary / parseInt(calculation.Annual_Income__c);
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

    navigateToRecordPage(recordId) {
		this[NavigationMixin.Navigate]({
			type: "standard__recordPage",
			attributes: {
				recordId: recordId,
				objectApiName: "Employer_Burden_Calculation__c", 
				actionName: "view",
			},
		});
	}
}