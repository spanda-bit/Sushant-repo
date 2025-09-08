({
    doInit: function(component, event, helper) {
        const recordId = component.get("v.recordId");
        const isAccountRecord = recordId.startsWith("001");
        const isOpportunityRecord = recordId.startsWith("006");
        component.set('v.isAccountRecord', isAccountRecord);
        component.set('v.isOpportunityRecord', isOpportunityRecord);
        
        if(!isAccountRecord && !isOpportunityRecord){
            throw new Error(`Unsupported object for the record ${recordId} Only Account and Opportunity objects are supported`);
        }
        
        
        helper.loadData(component, event, helper);
        helper.loadLogs(component);
        
    },
})