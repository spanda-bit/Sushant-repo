import { LightningElement, track, wire } from 'lwc';
import { subscribe, unsubscribe, onError } from 'lightning/empApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getActiveCountries from '@salesforce/apex/PQT_QuoteCalculatorController.getActiveCountries';
import getPartnerConfiguration from '@salesforce/apex/PQT_QuoteCalculatorController.getPartnerConfiguration';
import processQuoteRequest from '@salesforce/apex/PQT_QuoteCalculatorController.processQuoteRequest';
import getRecentCalculations from '@salesforce/apex/PQT_QuoteCalculatorController.getRecentCalculations';
import getQuoteSummary from '@salesforce/apex/PQT_QuoteCalculatorController.getQuoteSummary';
import userId from '@salesforce/user/Id';

export default class QuoteCalculatorPartnerPortal extends LightningElement {
    // Header Inputs
    @track quoteNickname = '';
    @track vforceId = '';
    @track customerName = '';
    @track depositMonths = null;
    @track customerCountry = '';
    @track billingCurrency = '';
    
    // Fee Inputs
    @track managementFee = null;
    @track oneTimeSetupFee = null;
    @track transitionFee = null;
    
    // Fee Validation Errors
    @track managementFeeError = '';
    @track oneTimeSetupFeeError = '';
    @track transitionFeeError = '';
    
    // Professional Details
    @track quoteRows = [];
    maxRows = 20;
    
    // State Management
    @track isAfterCalculation = false;
    @track activeTab = 'input';
    @track isLoading = false;
    @track currentQuoteSummaryId = null;
    @track calculationResults = null;
    
    // Options
    @track countryOptions = [];
    @track professionalCountryOptions = [];
    @track currencyOptions = [];
    @track recentCalculations = [];
    
    // Fee Configuration
    feeConfiguration = {};
    
    // Platform Event
    subscription = null;
    channelName = '/event/Quote_Calculation_Complete__e';
    
    // Region to Currency Mapping
    regionCurrencyMap = {
        'APAC': ['SGD', 'AUD', 'CNY', 'USD'],
        'EMEA': ['EUR', 'GBP'],
        'Americas': ['CAD', 'USD']
    };

    connectedCallback() {
        this.loadActiveCountries();
        this.loadPartnerConfiguration();
        this.loadRecentCalculations();
        this.addRow();
        this.registerErrorListener();
        this.subscribeToEvents();
    }

    disconnectedCallback() {
        this.unsubscribeToEvents();
    }

    // Wire method to load active countries
    loadActiveCountries() {
        getActiveCountries()
            .then(result => {
                this.countryOptions = result.map(country => ({
                    label: country.Name,
                    value: country.Name,
                    region: country.Region__c
                }));
                this.professionalCountryOptions = [...this.countryOptions];
            })
            .catch(error => {
                this.showToast('Error', 'Failed to load countries', 'error');
                console.error('Error loading countries:', error);
            });
    }

    // Load partner configuration for fee validation
    loadPartnerConfiguration() {
        getPartnerConfiguration()
            .then(result => {
                this.feeConfiguration = result;
            })
            .catch(error => {
                console.error('Error loading partner configuration:', error);
            });
    }

    // Load recent calculations
    loadRecentCalculations() {
        getRecentCalculations()
            .then(result => {
                this.recentCalculations = result.map(calc => ({
                    ...calc,
                    formattedDate: this.formatDate(calc.Last_Calculation_Date__c || calc.Last_Modified_Date__c)
                }));
            })
            .catch(error => {
                console.error('Error loading recent calculations:', error);
            });
    }

    // Platform Event Subscription
    subscribeToEvents() {
        const messageCallback = (response) => {
            console.log('Platform Event received:', JSON.stringify(response));
            if (response.data.payload.User_Id__c === userId && 
                response.data.payload.Quote_Summary_Id__c === this.currentQuoteSummaryId) {
                this.handleCalculationComplete(response.data.payload);
            }
        };

        subscribe(this.channelName, -1, messageCallback).then(response => {
            this.subscription = response;
        });
    }

    unsubscribeToEvents() {
        if (this.subscription) {
            unsubscribe(this.subscription, response => {
                console.log('Unsubscribed from platform event');
            });
        }
    }

    registerErrorListener() {
        onError(error => {
            console.error('Platform Event error:', error);
        });
    }

    // Handle customer country change
    handleCustomerCountryChange(event) {
        this.customerCountry = event.detail.value;
        this.updateCurrencyOptions();
    }

    // Update currency options based on selected country
    updateCurrencyOptions() {
        if (!this.customerCountry) {
            this.currencyOptions = [];
            return;
        }

        const selectedCountry = this.countryOptions.find(
            country => country.value === this.customerCountry
        );

        if (selectedCountry && selectedCountry.region) {
            const availableCurrencies = this.regionCurrencyMap[selectedCountry.region] || [];
            this.currencyOptions = availableCurrencies.map(currency => ({
                label: currency,
                value: currency
            }));
            
            // Reset currency if not in available options
            if (!availableCurrencies.includes(this.billingCurrency)) {
                this.billingCurrency = '';
            }
        }
    }

    // Handle header input changes
    handleHeaderInputChange(event) {
        const field = event.target.dataset.field;
        this[field] = event.target.value;
    }

    // Handle fee changes with validation
    handleFeeChange(event) {
        const field = event.target.dataset.field;
        const value = parseFloat(event.target.value) || 0;
        this[field] = value;
        this.validateFee(field, value);
    }

    // Validate fee against configuration
    validateFee(feeType, value) {
        const errorField = `${feeType}Error`;
        this[errorField] = '';

        if (!this.billingCurrency || !this.feeConfiguration[this.billingCurrency]) {
            return;
        }

        const config = this.feeConfiguration[this.billingCurrency][feeType];
        if (!config) return;

        if (config.min && value < config.min) {
            this[errorField] = `Minimum value is ${config.min}`;
        } else if (config.max && value > config.max) {
            this[errorField] = `Maximum value is ${config.max}`;
        }
    }

    // Add new row
    addRow() {
        if (this.quoteRows.length >= this.maxRows) {
            return;
        }

        const newRow = {
            id: Date.now() + Math.random(),
            country: '',
            quantity: null,
            annualBaseSalary: null,
            annualVariableSalary: null
        };

        this.quoteRows = [...this.quoteRows, newRow];
    }

    // Delete last row
    deleteLastRow() {
        if (this.quoteRows.length > 1) {
            this.quoteRows = this.quoteRows.slice(0, -1);
        }
    }

    // Handle row input changes
    handleRowInputChange(event) {
        const rowId = event.target.dataset.id;
        const fieldName = event.target.dataset.field;
        let value = event.target.value;

        if (fieldName === 'quantity') {
            value = value ? parseInt(value, 10) : null;
        }

        this.quoteRows = this.quoteRows.map(row => {
            if (row.id == rowId) {
                return { ...row, [fieldName]: value };
            }
            return row;
        });
    }

    // Handle calculate/recalculate button click
    handleClickCalculate() {
        if (!this.validateInputs()) {
            return;
        }

        this.isLoading = true;
        const quoteData = this.prepareQuoteData();
        console.log('Preparing quote data:', JSON.stringify(quoteData));
        processQuoteRequest({ 
            quoteSummaryId: this.currentQuoteSummaryId,
            jsonInput: JSON.stringify(quoteData)
        })
        .then(result => {
            this.currentQuoteSummaryId = result.quoteSummaryId;
            // Wait for platform event
        })
        .catch(error => {
            this.isLoading = false;
            this.showToast('Error', 'Failed to calculate quote', 'error');
            console.log('Json Data '+JSON.stringify(quoteData))
            console.error('Error calculating quote:', error);
        });
    }

    // Handle calculation complete from platform event
    handleCalculationComplete(eventData) {
        this.isLoading = false;
        
        if (eventData.Success__c) {
            // Reload the quote summary to get updated totals
            this.loadQuoteSummary(this.currentQuoteSummaryId);
            this.showToast('Success', 'Quote calculated successfully', 'success');
        } else {
            this.showToast('Error', eventData.Error_Message__c || 'Failed to calculate quote', 'error');
        }
    }

    // Handle recent calculation click
    handleRecentCalculationClick(event) {
        const quoteSummaryId = event.target.dataset.id;
        this.loadQuoteSummary(quoteSummaryId);
    }

    // Load quote summary
    loadQuoteSummary(quoteSummaryId) {
        this.isLoading = true;
        
        getQuoteSummary({ quoteSummaryId })
            .then(result => {
                this.populateFromQuoteSummary(result);
                this.currentQuoteSummaryId = quoteSummaryId;
                this.isAfterCalculation = true;
                this.activeTab = 'output';
                this.isLoading = false;
            })
            .catch(error => {
                this.isLoading = false;
                this.showToast('Error', 'Failed to load quote summary', 'error');
                console.error('Error loading quote summary:', error);
            });
    }

    // Populate form from quote summary
    populateFromQuoteSummary(quoteSummary) {
        // Populate header fields
        this.quoteNickname = quoteSummary.Name || '';
        this.vforceId = quoteSummary.VForce_Id__c || '';
        this.customerName = quoteSummary.Customer_Name__c || '';
        this.depositMonths = quoteSummary.Deposit_Months__c || null;
        // Use ISO code from the related Country record
        this.customerCountry = quoteSummary.Customer_Country__r ? quoteSummary.Customer_Country__r.ISO_2_Code__c : '';
        this.billingCurrency = quoteSummary.Billing_Currency__c || '';
        this.managementFee = quoteSummary.Management_Fee__c || null;
        this.oneTimeSetupFee = quoteSummary.One_Time_Setup_Fee__c || null;
        this.transitionFee = quoteSummary.Transition_Fee__c || null;

        // Update currency options
        this.updateCurrencyOptions();

        // Populate professional details
        if (quoteSummary.Input_Professional_Details_JSON__c) {
            const professionalDetails = JSON.parse(quoteSummary.Input_Professional_Details_JSON__c);
            this.quoteRows = professionalDetails.map((detail, index) => ({
                id: Date.now() + index,
                country: detail.countryCode,
                quantity: detail.quantity,
                annualBaseSalary: detail.basePay,
                annualVariableSalary: detail.variablePay
            }));
        }

        // Load calculation results if available
        if (quoteSummary.CPQ_Quote__c) {
            this.calculationResults = {
                quoteId: quoteSummary.CPQ_Quote__r.Name,
                totalGPFees: quoteSummary.Total_G_P_Fees__c,
                totalProfessionalSalary: quoteSummary.Total_Professional_Salary__c,
                totalCompliantEmployment: quoteSummary.Total_Compliant_Employment__c,
                totalMonthlyCosts: quoteSummary.Total_Monthly_Costs__c,
                totalAnnualCosts: quoteSummary.Total_Annual_Costs__c,
                totalOtherCountryCosts: quoteSummary.Total_Other_Country_Costs__c,
                totalDeposit: quoteSummary.Total_Deposit__c,
                status: quoteSummary.Status__c,
                createdDate: this.formatDate(quoteSummary.Last_Calculation_Date__c)
            };
        }
    }

    // Start new calculation
    handleStartNewCalculation() {
        // Clear all fields
        this.quoteNickname = '';
        this.vforceId = '';
        this.customerName = '';
        this.depositMonths = null;
        this.customerCountry = '';
        this.billingCurrency = '';
        this.managementFee = null;
        this.oneTimeSetupFee = null;
        this.transitionFee = null;
        
        // Clear errors
        this.managementFeeError = '';
        this.oneTimeSetupFeeError = '';
        this.transitionFeeError = '';
        
        // Reset professional details
        this.quoteRows = [];
        this.addRow();
        
        // Reset state
        this.isAfterCalculation = false;
        this.activeTab = 'input';
        this.currentQuoteSummaryId = null;
        this.calculationResults = null;
        
        // Reload recent calculations
        this.loadRecentCalculations();
    }

    // Prepare quote data for apex
    prepareQuoteData() {
        const professionalDetails = this.quoteRows.map(row => ({
            countryCode: row.country,
            quantity: row.quantity,
            annualBaseSalary: row.annualBaseSalary,
            annualVariableSalary    : row.annualVariableSalary || 0,
            residencyStatus: 'Resident' 
        }));

        return {
            state: this.isAfterCalculation ? 'After Calculation' : 'Before Calculation',
            quoteNickname: this.quoteNickname,
            vforceId: this.vforceId,
            customerName: this.customerName,
            depositInMonths: this.depositMonths,
            customerCountry: this.customerCountry,
            billingCurrency: this.billingCurrency,
            managementFee: this.managementFee,
            oneTimeSetupFee: this.oneTimeSetupFee,
            transitionFee: this.transitionFee,
            quoteRows: professionalDetails,
        };
    }

    // Validate inputs
    validateInputs() {
        let isValid = true;

        // Validate required header fields
        if (!this.quoteNickname || !this.customerName || !this.customerCountry || !this.billingCurrency) {
            this.showToast('Error', 'Please fill in all required fields', 'error');
            isValid = false;
        }

        // Validate fees
        if (this.managementFeeError || this.oneTimeSetupFeeError || this.transitionFeeError) {
            this.showToast('Error', 'Please correct the fee validation errors', 'error');
            isValid = false;
        }

        // Validate at least one professional row
        if (this.quoteRows.length === 0) {
            this.showToast('Error', 'Please add at least one professional', 'error');
            isValid = false;
        }

        // Validate professional rows
        for (let row of this.quoteRows) {
            if (!row.country || !row.quantity || !row.annualBaseSalary) {
                this.showToast('Error', 'Please complete all required fields for each professional', 'error');
                isValid = false;
                break;
            }
        }

        return isValid;
    }

    // Utility methods
    formatDate(dateString) {
        if (!dateString) return '';
        const date = new Date(dateString);
        return date.toLocaleDateString();
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(event);
    }

    // Getters
    get numberedQuoteRows() {
        return this.quoteRows.map((row, index) => ({
            ...row,
            rowNumber: index + 1
        }));
    }

    get isDeleteButtonDisabled() {
        return this.quoteRows.length <= 1;
    }

    get canAddRow() {
        return this.quoteRows.length < this.maxRows;
    }

    get calculateButtonLabel() {
        return this.isAfterCalculation ? 'Recalculate' : 'Calculate';
    }

    get isCalculateDisabled() {
        return this.isLoading || 
               !this.quoteNickname || 
               !this.customerName || 
               !this.customerCountry || 
               !this.billingCurrency ||
               this.quoteRows.length === 0;
    }

    get hasRecentCalculations() {
        return this.recentCalculations && this.recentCalculations.length > 0;
    }

    get isCurrencyDisabled() {
        return !this.customerCountry;
    }

    get areFeeFieldsDisabled() {
        return !this.billingCurrency;
    }
}