({
	doInit: function(component, event, helper) {
        const logPrefix = "[SFDC2GP] ";
        const recordId = component.get("v.recordId");
        console.info(logPrefix + " getting dtos for country " + recordId);
        
        const action = component.get("c.getDtos");
        action.setParams({
            recordId: recordId
        });
        
        component.set('v.columns', [
            { label: 'Name', fieldName: 'linkName', type: 'url', 
             typeAttributes:{label:{fieldName: 'Name'}} },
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
            },
            { label: 'Payload', fieldName: 'Payload__c', type: 'text', wrapText : true}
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
})