({
	loadRelatedRecords : function(component, recordId, methodName, viewName) {

        console.info("getting Lead related records" + methodName);
        
        const action = component.get(methodName);
        action.setParams({
            recordId: recordId
        });
        
        action.setCallback(this, function(response) {
            const state = response.getState();
            console.info("state " + state);
            if (state === "SUCCESS") {
                const records = response.getReturnValue();
                console.info('records for '+methodName);
                console.info(records);
                component.set(viewName, records);
                
            }else {
                console.error("Error: " + JSON.stringify(response.getError()));
                
            }
        });
        
        $A.enqueueAction(action);
	},
    
})