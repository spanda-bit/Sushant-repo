({
    doInit: function(component, event, helper) {
        const recordId = component.get("v.recordId");
        
        const logPrefix = "[SFDC2GP] ";
        console.info(logPrefix + "getting contracted prices for the account " + recordId);
        
        const action = component.get("c.getContractedPrices");
        action.setParams({
            accountId: recordId
        });
        
        // { label: 'Active', fieldName: 'GP_Is_Active__c', type: 'text' },
        component.set('v.columns', [
            { label: 'Name', fieldName: 'linkName', type: 'url', initialWidth: '10',
             typeAttributes:{label:{fieldName: 'Name'}} },
            { label: 'Product', fieldName: 'GP_Product_Name__c', type: 'text', wrapText : true },
            { label: 'Amount', fieldName: 'SBQQ__Price__c', type: 'number', wrapText : true },
            { label: 'Percentage', fieldName: 'Percentage_Price_operational__c', type: 'number', wrapText : true },
            { label: 'Effective Date', fieldName: 'SBQQ__EffectiveDate__c', type: 'date', wrapText : true },
            { label: 'Expiration Date', fieldName: 'SBQQ__ExpirationDate__c', type: 'date', wrapText : true },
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
             }
            },
            { label: 'Status', fieldName: 'status', type: 'text', sortable: false, wrapText : true,
             cellAttributes: {
                 iconName: { fieldName: 'statusIcon' },
                 iconPosition: 'left'
                 
             }}
            
            
        ]);
        
        action.setCallback(this, function(response) {
            const state = response.getState();
            console.info(logPrefix + "state " + state);
            if (state === "SUCCESS") {
                const records = response.getReturnValue();
                records.forEach(function(record){
                    record.linkName = '/'+record.Id;
                    if(record.GPP_Last_Pricing_Sync_Up_Date__c){
                        if(record.GPP_Last_Pricing_Sync_Up_Error_Message__c){
                            record.status = record.GPP_Last_Pricing_Sync_Up_Error_Message__c;
                            record.statusIcon =  'utility:warning';
                        }else{
                            record.status = '';
                            record.statusIcon =  'utility:success';
                        }
                    }else{
                        record.status = '';
                        record.statusIcon =  'utility:clock';
                    }
                });
                
                component.set('v.data', records);
            } else{
                console.error(logPrefix + "Error: " + JSON.stringify(response.getError())); 
            }
        });
        $A.enqueueAction(action);
        
    },
})