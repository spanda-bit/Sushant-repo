({
    doInit : function(component, event, helper) {
        helper.loadTestsResultsSummary(component);
        helper.loadCronJobInfo(component);
    },
    
    refresh : function(component, event, helper) {
        event.getSource().set("v.label","Loading...");
        helper.loadTestsResultsSummary(component, function(){
            event.getSource().set("v.label","Refresh");
        });
    },
    
    handleRowAction : function(component, event, helper) {
        console.info('handleRowAction');
        const row = event.getParam('row');
        const action = event.getParam('action');
        //const testRunResultId = event.sp.row.id;
        const testRunResultId = row.id;
        const actionName = action.name;
        console.info('testRunResultId',testRunResultId);
        switch (actionName) {
            case 'view':
                component.set('v.resultsTitle', 'Tests failures');
                helper.loadTestsResults(component, testRunResultId, "c.getTestsResults");
                break;
            case 'slowest':
                component.set('v.resultsTitle', 'The slowest tests');
                helper.loadTestsResults(component, testRunResultId, "c.getTestsResultsSlowest");
                break;
        }

    },
    
    doExecuteTests : function(component, event, helper) {
        event.getSource().set("v.label","Loading...");
        helper.doExecuteTests(component, event, helper, function(){
            event.getSource().set("v.label","Execute tests");
        });    
    },
    
    doScheduleCronJob : function(component, event, helper) {
        helper.doScheduleCronJob(component, event, helper);    
    }
    
})