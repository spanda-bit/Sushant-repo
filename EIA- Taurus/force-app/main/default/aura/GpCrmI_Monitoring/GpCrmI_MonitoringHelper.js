({
    loadData : function(component, event, helper, callback) {
        const recordId = component.get("v.recordId");
        const logPrefix = "[SFDC2GP] ";
        
        
        if (recordId.startsWith("001")) {
            helper.loadAccountStatus(component, event,helper);
        } else if (recordId.startsWith("006")) {
            helper.loadOpportunityStatus(component, event, helper);            
        }else{
            throw new Error(`Unsupported object for the record ${recordId} 
                            Only Account and Opportunity objects are supported`);
        }
    },
    
    loadAccountStatus : function(component, event, helper) {
        helper.loadDtos(component, event, helper, 'getDtosAccount');            
    },
    
    loadOpportunityStatus : function(component, event, helper) {
        helper.loadDtos(component, event, helper, 'getDtosOpportunity');            
    },
    
    loadDtos : function(component, event, helper, method) {
        const logPrefix = "[SFDC2GP] ";
        const recordId = component.get("v.recordId");
        console.info(logPrefix + "getting dtos for opportunity " + recordId);
        
        const action = component.get("c."+method);
        action.setParams({
            recordId: recordId
        });
        
        component.set('v.columns', [
            { label: 'Name', fieldName: 'linkName', type: 'url', 
             typeAttributes:{label:{fieldName: 'Name'}} },
            { label: 'Payload Type', fieldName: 'PayloadType__c', type: 'text' },
            { label: 'Synced By', fieldName: 'nameCreatedBy', type: 'text' },
            { label: 'When', fieldName: 'CreatedDate', type: 'date',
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
            }
        ]);
        
        action.setCallback(this, function(response) {
            const state = response.getState();
            console.info(logPrefix + "state " + state);
            if (state === "SUCCESS") {
                const records = response.getReturnValue();
                records.forEach(function(record){
                    record.linkName = '/'+record.Id;
                    record.payloadType = record.PayloadType__c;
                    record.nameCreatedBy = record.CreatedBy.Name; 
                    
                });
                component.set('v.data', records);
            } else{
                console.error(logPrefix + "Error: " + JSON.stringify(response.getError()));
            }
            
        });
        $A.enqueueAction(action);
    },
    
    loadLogs : function(component) {
        const logPrefix = "[SFDC2GP] ";
        const recordId = component.get("v.recordId");
        console.info(logPrefix + "getting logs for: " + recordId);
        
        const action = component.get("c.getLogs");
        action.setParams({
            recordId: recordId
        });
        
        component.set('v.columnsLogs', [
            { label: 'Name', fieldName: 'linkName', type: 'url', 
             typeAttributes:{label:{fieldName: 'Name'}} },
            { label: 'Log', fieldName: 'Log__c', type: 'text' },
            { label: 'Level', fieldName: 'Level__c', type: 'text' },
            { label: 'Log By', fieldName: 'nameCreatedBy', type: 'text' },
            { label: 'When', fieldName: 'CreatedDate', type: 'date',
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
            }
        ]);
        
        action.setCallback(this, function(response) {
            const state = response.getState();
            console.info(logPrefix + "state " + state);
            if (state === "SUCCESS") {
                const records = response.getReturnValue();
                records.forEach(function(record){
                    record.linkName = '/'+record.Id;
                    record.nameCreatedBy = record.CreatedBy.Name; 
                    
                });
                component.set('v.dataLogs', records);
            } else{
                console.error(logPrefix + "Error: " + JSON.stringify(response.getError()));
            }
            
        });
        $A.enqueueAction(action);
    },
    
})