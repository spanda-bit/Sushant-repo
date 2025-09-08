({
    doInit: function(component, event, helper) {
        const recordId = component.get("v.recordId");
        
        const logPrefix = "[SFDC2GP] ";
        console.info(logPrefix + "getting country specific fees for the country " + recordId);
        
        let pricingDataLink = '';  // example: https://work-uat.dev.gpdev.us/pricing/country/br/fees
        const host = window.location.host; // example: globalizationpartners--starforce.sandbox.lightning.force.com
        let baseUrl = 'https://goglobal.globalization-partners.com';
        if(host.includes('--starforce.sandbox')){
            baseUrl = 'https://work-uat.dev.gpdev.us';
        }else if(host.includes('--gpuat.sandbox')){
            baseUrl = 'https://uat.release.globalization-partners.us';
        } else if(host.includes('.sandbox')){
            baseUrl = 'no-mapped-env';
        } 
        component.set("v.gppBaseUrl", baseUrl);
        
        const action = component.get("c.getCountrySpecificFees");
        action.setParams({
            countryId: recordId
        });
        
        const supportedFees = ['INDIRECT_TAX', 'EXPENSE_MARKUP', 'EEB_LOCAL', 'EXPENSE_MARKUP_EXPAT', 'EEB_EXPAT',
                               'ADDITIONAL_MONTH', 'ADMINISTRATION_COSTS', 'BANKING', 'BONUS', 'HEALTH_INSPECTION',
                               'MEDICAL_EXAM', 'RENTAL', 'TRANSLATION', 'VACATION_PAY',
                               'VISA_DEPENDENT', 'VISA_DEPENDENT_RENEWAL', 'VISA_LONG_TERM_RESIDENCE', 'VISA_NEW_HIRE',
                               'VISA_OTHER', 'VISA_RENEWAL', 'WORKERS_COMPENSATION', 'PENSION', 'EMPLOYEE_INSURANCE',
                               'EMPLOYMENT_PASS', 'EMPLOYMENT_PASS_DEPENDENT', 'TAX',
                               'WORKPLACE_INSPECTION', 'MEDICAL_INSURANCE', 'INSURANCE_PREMIUM'];
        
        component.set("v.supportedFees", supportedFees);
        
        // { label: 'Active', fieldName: 'GP_Is_Active__c', type: 'text' },
        component.set('v.columns', [
            { label: 'Name', fieldName: 'linkName', type: 'url',
             typeAttributes:{label:{fieldName: 'Name'}} },
            { label: 'Product', fieldName: 'Product_Code__c', type: 'text', wrapText : true },
            { label: 'Effective Date', fieldName: 'Effective_Date__c', type: 'date', wrapText : true,
             typeAttributes:{
                 day: "2-digit",
                 month: "2-digit",
                 year: "numeric",
             }
            },
            { label: 'Created Date', fieldName: 'CreatedDate', type: 'date', wrapText : true,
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
             }
            },
            { label: 'Sync Date', fieldName: 'GPP_Last_Pricing_Sync_Up_Date__c', type: 'date', wrapText : true,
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
            { label: 'Status', fieldName: 'status', type: 'text', sortable: false, wrapText : true,
             cellAttributes: {
                 iconName: { fieldName: 'statusIcon' },
                 iconPosition: 'left'
                 
             }},
            { type: 'action', typeAttributes: { rowActions: [{label: 'Resync this fee', name: 'resyncFee', iconName: 'utility:sync'}] } }
        ]);
        
        action.setCallback(this, function(response) {
            const state = response.getState();
            console.info(logPrefix + "state " + state);
            if (state === "SUCCESS") {
                const records = response.getReturnValue();
                if(records.length > 0){
                    const isoCode = records[0].Country__r.ISO_2_Code__c;
                    pricingDataLink = `${baseUrl}/pricing/country/${isoCode.toLowerCase()}/fees`
                    component.set('v.pricingDataLink', pricingDataLink);
                    component.set('v.countryName', records[0].Country__r.Name);
                    component.set('v.countryIsoCode', isoCode);
                } 
                records.forEach(function(record){
                    record.linkName = '/'+record.Id;
                    if(record.Product__r.Name){
                        record.ProductName = record.Product__r.Name;
                    }else{
                        record.ProductName = 'no product';
                    }
                    //Status: may not be supported by pricing, not activated yet, or have normal integration status
                    if (!supportedFees.includes(record.Product_Code__c)) {
                        record.status = 'This fee is not supported by pricing engine.';
                        record.statusIcon = 'utility:error';
                    } else if (record.Activate_this_record__c == false) {
                        record.status = 'This fee has not been activated yet.'
                        record.statusIcon = 'utility:error';
                    } else {
                        if(record.GPP_Last_Pricing_Sync_Up_Date__c){
                            if(record.GPP_Last_Pricing_Sync_Up_Error_Message__c){
                                record.status = record.GPP_Last_Pricing_Sync_Up_Error_Message__c;
                                record.statusIcon =  'utility:warning';
                            }else{
                                record.status = '';
                                record.statusIcon =  'utility:success';
                            }
                        } else {
                            record.status = '';
                            record.statusIcon =  'utility:clock';
                        }
                    }
                });
                
                
                
                component.set('v.data', records);
            } else{
                console.error(logPrefix + "Error: " + JSON.stringify(response.getError())); 
            }
        });
        $A.enqueueAction(action);
        
    },
    
    reSync: function(component, event, helper) {
        const countryIsoCode = component.get("v.countryIsoCode");
        
        const logPrefix = "[SFDC2GP] ";
        console.info(logPrefix + "resyncing country specific fees for " + countryIsoCode);
        
        const action = component.get("c.doReSync");
        action.setParams({
            countryIsoCode: countryIsoCode
        });
        
        event.getSource().set("v.label","Wait...");
        
        action.setCallback(this, function(response) {
            const state = response.getState();
            console.info(logPrefix + "state " + state);
            
            if (state === "SUCCESS") {
                console.info(logPrefix + " resync done ");
                const toastEvent = $A.get("e.force:showToast"); // to show a toast message
                toastEvent.setParams({
                    "title": "Done",
                    "type": "success",
                    "message": "Record sent to GPP to be re-synced"
                });
                toastEvent.fire();
            } else{
                console.error(logPrefix + "Error: " + JSON.stringify(response.getError())); 
                alert(JSON.stringify(response.getError()));
            }
            event.getSource().set("v.label","Re-sync");
        });
        $A.enqueueAction(action);
        
    },
    
    handleRowAction: function (component, event, helper) { 
        var buttonAction = event.getParam('action');
        var row = event.getParam('row');
        
        const logPrefix = "[SFDC2GP] ";
        console.info(logPrefix + "resyncing one country specific fee: " + row.Id);
        
        let message = "The record is being resynced...";
        if (row.statusIcon == 'utility:error') {
            message = "Note that fees which are not activated or accepted by pricing service will not be re-synced.";
        }
        
        const recordSentToastEvent = $A.get("e.force:showToast"); // to show a toast message
        recordSentToastEvent.setParams({
            "title": "Wait...",
            "type": "info",
            "message": message
        });
        recordSentToastEvent.fire();
        
        const action = component.get("c.doReSyncFee");
        action.setParams({
            feeId: row.Id
        });
        
        action.setCallback(this, function(response) {
            const state = response.getState();
            console.info(logPrefix + "state " + state);
            
            if (state === "SUCCESS") {
                console.info(logPrefix + " resync done ");
                const toastEvent = $A.get("e.force:showToast"); // to show a toast message
                toastEvent.setParams({
                    "title": "Done",
                    "type": "success",
                    "message": "Record sent to GPP to be re-synced. Refresh the page in a while to see the status."
                });
                toastEvent.fire();
            } else{
                console.error(logPrefix + "Error: " + JSON.stringify(response.getError())); 
                alert(JSON.stringify(response.getError()));
            }
        });
        
        switch (buttonAction.name) {
                //the only button in the datatable
            case 'resyncFee':
                $A.enqueueAction(action);
                break;
        }
    },
})