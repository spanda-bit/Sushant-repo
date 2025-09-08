({
    doInit : function(component, event, helper) {
        helper.loadOpportunities(component);
        helper.setCurrencies(component, helper, 'MSA');
        
        const allCurrencies = ["USD", "CAD", "EUR", "GBP", "SGD", "AUD"];
        component.set('v.allCurrencies', allCurrencies);
    },
    
    openDESFormModal : function(component, event, helper) {
        component.set('v.showDESForm', true);
        const random = helper.randomString(8);
        const desId = 'des-test-'+random;
        const leadEmail = desId+'@test.com';
        const leadName = 'DES test '+random;
        component.find("desId").set("v.value", desId);
        component.find("leadName").set("v.value", leadName);
        component.find("leadEmail").set("v.value", leadEmail);
    },
    
    
    
    closeDESFormModal : function(component, event, helper) {
        component.set('v.showDESForm', false);
    },
    
    openContractorOptInFormModal : function(component, event, helper) {
        component.set('v.showContractorOptInForm', true);
    },
    
    closeContractorOptInFormModal : function(component, event, helper) {
        component.set('v.showContractorOptInForm', false);
    },
    
    openSelfServeFormModal : function(component, event, helper) {
        const random = (Math.random() + 1).toString(36).substring(7);
        component.set('v.companyName', 'Self Serve Test '+random);
        component.set('v.showSelfServeForm', true);
    },
    
    closeSelfServeFormModal : function(component, event, helper) {
        component.set('v.showSelfServeForm', false);
    },
    
    openOpptyFormModal : function(component, event, helper) {
        component.set('v.showOpptyForm', true);
        component.set('v.isCpq1', false);
        component.set('v.isExistingBusiness', false);
    },
    openOpptyCpq1FormModal : function(component, event, helper) {
        component.set('v.showOpptyForm', true);
        component.set('v.isCpq1', true);
        component.set('v.isExistingBusiness', true);
        helper.loadCpq1Candidates(component)
    },
    closeOpptyFormModal : function(component, event, helper) {
        component.set('v.isExistingBusiness', false);
        component.set('v.showOpptyForm', false);
    },
    closeErrorMessageModal : function(component, event, helper) {
        component.set('v.showErrorMessage', false);
        component.set('v.errorMessage', '');
    },
    refreshData : function(component, event, helper) {
        component.set('v.showLoading', true);
        helper.loadOpportunities(component, function(){
            component.set('v.showLoading', false);
        });
    },
    
    createDESPlatformEvent : function(component, event, helper) {
        component.set('v.showDESForm', false);
        const desId = component.find("desId").get("v.value");
        const leadName = component.find("leadName").get("v.value");
        const leadEmail = component.find("leadEmail").get("v.value");
        
        const params = JSON.stringify({
            desId: desId, 
            leadName: leadName, 
            leadEmail: leadEmail});
        
        helper.createDESPlatformEvent(component, helper, params);
    },
    
    createContractorOptInPlatformEvent : function(component, event, helper) {
        component.set('v.showContractorOptInForm', false);
        const accountId = component.find("accountId").get("v.value");
        const params = JSON.stringify({accountId: accountId});
        helper.createContractorOptInPlatformEvent(component, helper, params);
    },
    
    createSelfServe : function(component, event, helper) {
        component.set('v.showSelfServeForm', false);
        const companyName = component.find("companyName").get("v.value");
        const currencyName = component.find("currency").get("v.value");
        const params = JSON.stringify({companyName: companyName, currencyName: currencyName});
        helper.createSelfServe(component, helper, params);
    },
    
    createOpptyWithoutParams : function(component, event, helper) {
        component.set('v.showOpptyForm', false);
        const newOrExistingBusiness = component.find("newOrExistingBusiness").get("v.value");
        const withQuote = component.find("withQuote").get("v.value");
        const withMsa = component.find("withMsa").get("v.value");
        const currencyName = component.find("currency").get("v.value");
        const paymentMethod = component.find("paymentMethod").get("v.value");
        const msaType = component.find("msaType").get("v.value");
        const pricingModel = component.find("pricingModel").get("v.value");
        const accountField = component.find("accountId");
        
        let accountId;
        const isCpq1 = component.get('v.isCpq1');
        if(isCpq1){
            accountId = component.find("accountIdSelect").get("v.value");
        }else{
            accountId = accountField !== undefined ? accountField.get("v.value") : null;
        }
        
        console.info("newOrExistingBusiness "+newOrExistingBusiness);
        
        console.info("withQuote "+withQuote);
        console.info("withMsa "+withMsa);
        console.info("currency "+currencyName);
        console.info("paymentMethod "+paymentMethod);
        console.info("msaType "+msaType);
        console.info("pricingModel "+pricingModel);
        console.info("accountId "+accountId);
        
        const params = JSON.stringify({
            withQuote: withQuote, 
            withMsa: withMsa, 
            newOrExistingBusiness: newOrExistingBusiness,
            currencyName: currencyName, 
            paymentMethod: paymentMethod, 
            msaType: msaType,
            pricingModel: pricingModel,
            accountId: accountId});
        console.info("params "+params);        
        helper.createOpptyWithParams(component, helper, params);
    },
    
    handleRowAction: function (component, event, helper) {
        const logPrefix = "[SFDC2GP]";
        var action = event.getParam('action');
        var row = event.getParam('row');
        
        const actionName = action.name.split('_')[0];
        const country = action.name.split('_')[1];
        
        console.info(`${logPrefix} action: ${action.name}`);
        
        switch (actionName) {
            case 'creditcheckcompleted':
                helper.creditCheckCompleted(component, helper, row.Name);
                break;
            case 'creditcheckdeclined':
                helper.creditCheckDeclined(component, helper, row.Name);
                break;
            case 'creditcheckreview':
                helper.creditCheckReview(component, helper, row.Name);
                break;
            case 'creditcheckapproved':
                helper.creditCheckApproved(component, helper, row.Name);
                break;
            default:
                throw new Error('unsupported action '+actionName);
        }
    },
    createOpptyWithoutQuote : function(component, event, helper) {
        helper.createOppty(component, helper, 'c.createOpportunityWithoutQuote');
    },
    createOpptyWithoutMsa : function(component, event, helper) {
        helper.createOppty(component, helper, 'c.createOpportunityWithoutMsa');
    },
    createFullOppty : function(component, event, helper) {
        helper.createOppty(component, helper, 'c.createOpportunityFullRandom');
    },
    
    createFullOpptyExistingBusiness : function(component, event, helper) {
        helper.createOppty(component, helper, 'c.createOpportunityFullExistingBusiness');
    },
    
    createOpptyExistingBusinessWithoutQuote : function(component, event, helper) {
        helper.createOppty(component, helper, 'c.createOpportunityWithoutQuoteExistingBusiness');
    },
    
    createOpptyExistingBusinessWithoutMsa : function(component, event, helper) {
        helper.createOppty(component, helper, 'c.createOpportunityWithoutMsaExistingBusiness');
    },
    
    createPartnerAccount : function(component, event, helper) {
        helper.createPartnerAccount(component, helper);
    },
    
    onMsaChange : function(component, event, helper) {
        const selectedMsa = component.find("msaType").get("v.value");
        console.info(`selected msa: ${selectedMsa}`);
        helper.setCurrencies(component, helper, selectedMsa);
    },
    
    onCurrencyChange : function(component, event, helper) {
        const selectedCurrency = component.find("currency").get("v.value");
        console.info(`selected currency: ${selectedCurrency}`);
        helper.setPaymentMethods(component, selectedCurrency);
    },
    
    onBusinessChange: function(component, event, helper) {
        const selectedBusiness = component.find("newOrExistingBusiness").get("v.value");
        console.info(`selected business: ${selectedBusiness}`);
        if(selectedBusiness === "existingBusiness") 
            component.set('v.isExistingBusiness', true);
        else 
            component.set('v.isExistingBusiness', false);
    },
    
   

})