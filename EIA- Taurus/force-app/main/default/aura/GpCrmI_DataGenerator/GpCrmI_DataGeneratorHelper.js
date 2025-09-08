({
    
    
    creditCheckCompleted : function(component, helper, opptyName) {
        helper.callCreditCheck(component, helper, opptyName, 'doCreditCheckCompleted');
    },
    
    creditCheckDeclined : function(component, helper, opptyName) {
        helper.callCreditCheck(component, helper, opptyName, 'doCreditCheckDeclined');
    },
    
    creditCheckReview : function(component, helper, opptyName) {
        helper.callCreditCheck(component, helper, opptyName, 'doCreditCheckReview');
    },
    
    creditCheckApproved : function(component, helper, opptyName) {
        helper.callCreditCheck(component, helper, opptyName, 'doCreditCheckApproved');
    },
    
    callCreditCheck : function(component, helper, opptyName, methodName) {
        const logPrefix = "[SFDC2GP]";
        component.set('v.showLoading', true);
        const action = component.get('c.'+methodName);
        console.info(`${logPrefix} credit check declined to oppty ${opptyName}`);
        action.setParams({
            opptyName: opptyName
        });
        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") { 
                console.info(logPrefix + 'credit check updated');
                helper.loadOpportunities(component);
            }else {
                console.error(logPrefix + " Error: " + JSON.stringify(response.getError()));
                alert(JSON.stringify(response.getError()));
            }
            component.set('v.showLoading', false);
        });
        $A.enqueueAction(action);
    },

    randomString : function(length) {
        const chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890";
        let output = "";
        for(let x = 0; x < length; x++) {
            const i = Math.floor(Math.random() * 62);
            output += chars.charAt(i);
        }
        return output;
    },
    
    createDESPlatformEvent : function(component, helper, params) {
        const logPrefix = "[SFDC2GP]";
        component.set('v.showLoading', true);
        const action = component.get('c.doCreateDESPlatformEvent');
        action.setParams({
            params: params
        });
        console.info('doCreateDESPlatformEvent', params);
        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                console.info(logPrefix + " DES platform event created");
            }else {
                console.error(logPrefix + " Error: " + JSON.stringify(response.getError()));
                component.set('v.showErrorMessage', true);
                component.set('v.errorMessage', JSON.stringify(response.getError(), null, 2));
                
            }
            component.set('v.showLoading', false);
            
        });
        $A.enqueueAction(action);
    },
    
    createContractorOptInPlatformEvent : function(component, helper, params) {
        const logPrefix = "[SFDC2GP]";
        component.set('v.showLoading', true);
        const action = component.get('c.doCreateContractorOptInPlatformEvent');
        action.setParams({
            params: params
        });
        console.info('doCreateContractorOptInPlatformEvent', params);
        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                console.info(logPrefix + " Contractor opt in platform event created");
            }else {
                console.error(logPrefix + " Error: " + JSON.stringify(response.getError()));
                component.set('v.showErrorMessage', true);
                component.set('v.errorMessage', JSON.stringify(response.getError(), null, 2));
                
            }
            component.set('v.showLoading', false);
            
        });
        $A.enqueueAction(action);
    },
    
    createSelfServe : function(component, helper, params) {
        const logPrefix = "[SFDC2GP]";
        component.set('v.showLoading', true);
        const action = component.get('c.doCreateSelfServe');
        action.setParams({
            params: params
        });
        console.info('doCreateSelfServe', params);
        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                console.info(logPrefix + " Self Serve created");
                helper.loadOpportunities(component);
            }else {
                console.error(logPrefix + " Error: " + JSON.stringify(response.getError()));
                component.set('v.showErrorMessage', true);
                component.set('v.errorMessage', JSON.stringify(response.getError(), null, 2));
                
            }
            component.set('v.showLoading', false);
            
        });
        $A.enqueueAction(action);
    },
    
    createOpptyWithParams : function(component, helper, params) {
        const logPrefix = "[SFDC2GP]";
        component.set('v.showLoading', true);
        const action = component.get('c.createOpportunityWithParams');
        action.setParams({
            params: params
        });
        console.info('createOpptyWithParams', params);
        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                console.info(logPrefix + " oppty created");
                helper.loadOpportunities(component);
            }else {
                console.error(logPrefix + " Error: " + JSON.stringify(response.getError()));
                component.set('v.showErrorMessage', true);
                component.set('v.errorMessage', JSON.stringify(response.getError(), null, 2));
                
            }
            component.set('v.showLoading', false);
            
        });
        $A.enqueueAction(action);    
    },
    
    createOppty : function(component, helper, method) {
        const logPrefix = "[SFDC2GP]";
        component.set('v.showLoading', true);
        const action = component.get(method);
        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                console.info(logPrefix + " oppty created");
                helper.loadOpportunities(component);
            }else {
                console.error(logPrefix + " Error: " + JSON.stringify(response.getError()));
                alert(JSON.stringify(response.getError()));
            }
            component.set('v.showLoading', false);
            
        });
        $A.enqueueAction(action);
    },
    
    loadOpportunities : function(component, callback) {
        const logPrefix = "[SFDC2GP]";
        
        const actions = [
            {label: 'credit_check_review', name: 'creditcheckreview', iconName: 'utility:call'},
            {label: 'credit_check_approved', name: 'creditcheckapproved', iconName: 'utility:check'},
            {label: 'credit_check_declined', name: 'creditcheckdeclined', iconName: 'utility:ban'},
            {label: 'credit_check_completed', name: 'creditcheckcompleted', iconName: 'utility:like'}
        ];
        
        component.set('v.columns', [
            { label: 'Name', fieldName: 'linkName', type: 'url', wrapText: true,
             typeAttributes:{label:{fieldName: 'Name'}} },
            { label: 'Type', fieldName: 'Type', type: 'text' },
            { label: 'Account', fieldName: 'linkAccount', type: 'url', wrapText: true,
             typeAttributes:{label:{fieldName: 'nameAccount'}} },
            { label: 'Primary Quote', fieldName: 'linkPrimaryQuote', type: 'url', 
             typeAttributes:{label:{fieldName: 'namePrimaryQuote'}} },
            { label: 'Pricing Model', fieldName: 'pricingModel', type: 'text' },
            { label: 'Credit Check', fieldName: 'creditCheck', type: 'text' },
            { label: 'Contracting Country', fieldName: 'ContractingCountry', type: 'text' },
            { label: 'Stage Name', fieldName: 'StageName', type: 'text' },
            { label: 'Created By', fieldName: 'nameCreatedBy', type: 'text' },
            { label: 'Created Date', fieldName: 'CreatedDate', type: 'date', wrapText: true,
             typeAttributes:{
                 day: "2-digit",
                 month: "2-digit",
                 year: "numeric",
                 timeZone: "UTC",
                 timeZoneName: "short",
                 hour: '2-digit',
                 minute: '2-digit',
                 second: '2-digit',
                 hour12: false
             }},
            { type: 'action', typeAttributes: { rowActions: actions } }
        ]);
        
        const action = component.get("c.getLatestOpportunities");
        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                console.info(logPrefix + " opptties loaded");
                const records = response.getReturnValue();
                records.forEach(function(record){
                    
                    record.linkName = '/'+record.Id;
                    
                    record.linkAccount = '#';
                    record.nameAccount = 'no Account';
                    record.pricingModel = '';  
                    if(record.Account){
                        record.linkAccount = '/'+record.Account.Id;
                        record.nameAccount = record.Account.Name; 
                        record.pricingModel = record.Account.Pricing_Model__c; 
                    }
                    
                    record.nameCreatedBy = record.CreatedBy.Name; 
                    
                    record.linkPrimaryQuote = '/#';
                    record.namePrimaryQuote = 'no quote';  
                    
                    record.linkMsa = '/#';
                    record.nameMsa = 'no msa';  
                    
                    record.ContractingCountry = record.Contracting_Country__c;
                    
                    if(record.SBQQ__PrimaryQuote__r){
                        record.linkPrimaryQuote = '/'+record.SBQQ__PrimaryQuote__c;
                        record.namePrimaryQuote = record.SBQQ__PrimaryQuote__r.Name;
                        
                    } 
                    record.creditCheck = record.DNBI__DnB_Status__c;
                });
                component.set('v.data', records);
            }else {
                console.error(logPrefix + " Error: " + JSON.stringify(response.getError()));
            }
            
            if(callback) callback();
        });
        $A.enqueueAction(action);
    },

    setCurrencies : function(component, helper, msaName) {
        let currencies;
        switch(msaName){
            case 'MSA':
                currencies = ["USD", "CAD"];
                break;
            case 'MSA - Ireland':
                currencies =  ["EUR", "GBP"];
                break;
            case 'MSA - Ireland for UK Client':
                currencies = ["EUR", "GBP"];
                break;
            case 'MSA - Singapore':
                currencies =  ["USD", "SGD", "AUD"];
                break;
            default: throw new Error(`Unsupported MSA type ${msaName}`)
        }
        component.set('v.selectedCurrency', currencies[0]);
        component.set('v.currencies', currencies);
        helper.setPaymentMethods(component, currencies[0]);
    },
    
    setPaymentMethods : function(component, currencyName) {
        switch(currencyName){
            case 'USD':
                component.set('v.paymentMethods', ["Wire", "ACH", "IAT"]);
                break;
            case 'CAD':
                component.set('v.paymentMethods', ["Wire", "IAT"]);
                break;
            case 'EUR':
                component.set('v.paymentMethods', ["Wire", "SEPA"]);
                break;
            case 'GBP':
                component.set('v.paymentMethods', ["Wire", "BACS"]);
                break;
            case 'SGD':
                component.set('v.paymentMethods', ["Wire", "Direct Debit"]);
                break;
            case 'AUD':
                component.set('v.paymentMethods', ["Wire", "Direct Debit"]);
                break;
            default: throw new Error(`Unsupported currency ${currencyName}`)
        }
        component.set('v.selectedPaymentMethod', 'Wire');
    },
    
    loadCpq1Candidates: function(component) {
        const logPrefix = "[SFDC2GP]";
        console.info(`${logPrefix} getting CPQ 1 candidates`);
        const action = component.get('c.doFindCpq1Candidates');
        
        const cpq1Accounts = [{accountId: 'none', accountName: '-- None --' }];
        
        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") { 
                const records = response.getReturnValue();
                console.log(records);
                records.forEach(function(record){
                    
                    if(!cpq1Accounts.some(e => e.accountId === record.AccountId)){
                        const item = {
                            accountId: record.AccountId,
                            accountName: `[${record.Account.Pricing_Model__c} - ${record.Account.CurrencyIsoCode}] ${record.Account.Name}`
                    };
                    cpq1Accounts.push(item);
                }
                
                    
                });
                component.set('v.cpq1Accounts', cpq1Accounts);
            }else {
                console.error(logPrefix + " Error: " + JSON.stringify(response.getError()));
                alert(JSON.stringify(response.getError()));
            }
            component.set('v.showLoading', false);
        });
        $A.enqueueAction(action);
    }
})