import { LightningElement, api, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import calculateEmployerBurden from '@salesforce/apex/EmployerBurdenCalculator.calculateEmployerBurden';
import getCurrencyFromCalculation from '@salesforce/apex/EmployerBurdenHelper.getCurrencyFromCalculation';
import getCountryOptions from '@salesforce/apex/EmployerBurdenHelper.getCountryOptions';
import getCalculationComponents from '@salesforce/apex/EmployerBurdenHelper.getCalculationComponents';
import getSubTerritories from '@salesforce/apex/EmployerBurdenHelper.getSubTerritories';


import getSubTerritoriesByCountry from '@salesforce/apex/EmployerBurdenHelper.getSubTerritoriesByCountry';








export default class EmployerBurdenCalculator extends LightningElement {
    
    @track subTerritoryOptions = [];
@track selectedSubTerritory = '';
    
    
    @api recordId;
    @track localCurrency;
    @track selectedCountry = '';
    @track countryOptions = [];
    @track subTerritoryData = [];
    @track calculationData = [];
    @track showSubTerritory = false;
    @track isGermany = false;
    @track annualIncome;
    @track calculationDate;

    @track calculationColumns = [
        { label: 'Name', fieldName: 'Name' },
        { label: 'Rate (%)', fieldName: 'Rate__c', type: 'percent' },
        { label: 'Applicable Income', fieldName: 'Applicable_Income__c', type: 'currency' },
        { label: 'Cost', fieldName: 'Cost__c', type: 'currency' },
        { label: '% of Annual Income', fieldName: 'of_Annual_Income__c', type: 'percent' },
        { label: 'Note', fieldName: 'Note__c' }
    ];

    @track subTerritoryColumns = [
        { label: 'Name', fieldName: 'Name' },
        { label: 'Rate', fieldName: 'Rate__c' },
        { label: 'Minimum Income', fieldName: 'Minimum_Income_Threshold__c' },
        { label: 'Maximum Income', fieldName: 'Maximum_Income_Threshold__c' }
    ];

    connectedCallback() {
        this.loadCurrency();
        this.loadCountryOptions();
        this.loadCalculationData();
        this.loadSubTerritories();
    }


handleCountryChange(event) {
    this.selectedCountry = event.detail.value;
    this.isGermany = this.selectedCountry === 'Germany';
    this.showSubTerritory = ['Germany', 'France'].includes(this.selectedCountry);

    // Fetch dynamic sub-territories based on country
    getSubTerritoriesByCountry({ country: this.selectedCountry })
        .then(result => {
            this.subTerritoryOptions = result.map(item => ({
                label: item.Name,
                value: item.Name
            }));
            this.selectedSubTerritory = ''; // reset selection
        })
        .catch(error => {
            this.showToast('Error loading sub-territories', error.body.message, 'error');
        });
}



    loadCurrency() {
        getCurrencyFromCalculation({ calculationId: this.recordId })
            .then(result => {
                this.localCurrency = result;
            })
            .catch(error => {
                this.showToast('Error loading currency', error.body.message, 'error');
            });
    }

    loadCountryOptions() {
        getCountryOptions()
            .then(result => {
                this.countryOptions = result;
            })
            .catch(error => {
                this.showToast('Error loading country options', error.body.message, 'error');
            });
    }

    loadCalculationData() {
        getCalculationComponents({ calculationId: this.recordId })
            .then(result => {
                this.calculationData = result;
            })
            .catch(error => {
                this.showToast('Error loading calculation data', error.body.message, 'error');
            });
    }

    loadSubTerritories() {
        getSubTerritories({ calculationId: this.recordId })
            .then(result => {
                this.subTerritoryData = result;
            })
            .catch(error => {
                this.showToast('Error loading sub-territory data', error.body.message, 'error');
            });
    }
/*
    handleCountryChange(event) {
        this.selectedCountry = event.detail.value;
        this.isGermany = this.selectedCountry === 'Germany';
        this.showSubTerritory = ['Germany', 'France'].includes(this.selectedCountry); // Example logic
    }
*/
    handleIncomeChange(event) {
        this.annualIncome = event.detail.value;
    }

    handleDateChange(event) {
        this.calculationDate = event.detail.value;
    }

    handleCalculate() {
        calculateEmployerBurden({ employerBurdenCalculationIds: [this.recordId] })
            .then(() => {
                this.showToast('Success', 'Employer burden calculated successfully.', 'success');
                this.loadCalculationData();
                this.loadSubTerritories();
            })
            .catch(error => {
                this.showToast('Error during calculation', error.body.message, 'error');
            });
    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }
}