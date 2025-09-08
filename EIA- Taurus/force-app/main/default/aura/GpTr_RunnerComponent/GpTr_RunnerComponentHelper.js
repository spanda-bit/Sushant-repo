({
    loadCronJobInfo : function(component) {
        const action = component.get("c.getCronJobInfo");
        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                const cronInfo = response.getReturnValue();
                if(cronInfo){
                    console.info('cron job info:')
                    console.info(cronInfo);
                    component.set('v.showCronJobErrorMessage', false);
                    let previous = cronInfo.PreviousFireTime;
                    if(!previous){
                        previous = 'Never executed';
                    }else{
                        previous = $A.localizationService.formatDate(
                            cronInfo.PreviousFireTime,
                            "MM/dd/yyyy, hh:mm:ss a"
                        );
                    }
                    
                    const next = $A.localizationService.formatDate(
                        cronInfo.NextFireTime,
                        "MM/dd/yyyy, hh:mm:ss a"
                    );
                    
                    component.set('v.previousExecutionJobDate', previous);
                    component.set('v.nextExecutionJobDate', next);                    
                }else{
                    component.set('v.showCronJobErrorMessage', true);
                    component.set('v.cronJobErrorMessage', 'No cron job created');
                }
                
            }else {
                console.error(" Error: " + JSON.stringify(response.getError()));
                component.set('v.showCronJobErrorMessage', true);
                component.set('v.cronJobErrorMessage', response.getError()[0].message);
            }
            
        });
        $A.enqueueAction(action);
    },
    loadTestsResultsSummary : function(component, callback) {
        const actions = [
            {label: 'view failures', name: 'view', iconName: 'utility:preview'},
            {label: 'view the slowest', name: 'slowest', iconName: 'utility:preview'}
        ];
        
            component.set('v.showTestResultDetails', false);
            component.set('v.columnsTestsSummary', [
            { label: 'Id', fieldName: 'id', type: 'text' },
            { label: 'Passed', fieldName: 'countTestsPassed', type: 'number' },
            { label: 'Failed', fieldName: 'countTestsFailed', type: 'number' },
            { label: 'Total', fieldName: 'countTestsTotal', type: 'number' },
            { label: 'Status', fieldName: 'testsStatus', type: 'text' },
            { label: 'Executed By', fieldName: 'CreatedBy', type: 'text' },
            { label: 'Date', fieldName: 'CreatedDate', type: 'date', wrapText: true,
            typeAttributes:{
                 day: "2-digit",
                 month: "2-digit",
                 year: "numeric"
             }},
            { type: 'action', typeAttributes: { rowActions: actions } }
            
            
        ]);
        
        console.info('getting tests summary');
        const action = component.get("c.getTestsResultsSummary");
        action.setCallback(this, function(response) {
            if(callback)callback();
            const state = response.getState();
            if (state === "SUCCESS") {
                const records = response.getReturnValue();
                const results = JSON.parse(records);
                results.forEach(function(record){
                    // record.buttonTestId = record.id;
                    // record.nameAccount = record.id;
                    //record.Success = record.failed ? 'No' : 'Yes';
                    //record.Completed = record.completed ? 'Yes' : 'No';
                    //record.Success = 'Yes';	
                    record.CreatedDate = record.createdDate;
                    record.CreatedBy = record.createdByName;
                    //record.Completed = record.countCompleted;
                    //record.Failed = record.countFailed;
                });
                console.info('results', results);
                component.set('v.dataTestsSummary', results);
            }else {
                console.error(" Error: " + JSON.stringify(response.getError()));
            }
            
        });
        $A.enqueueAction(action);
    },
    
    loadTestsResults : function(component, testRunResultId, method, columns) {
        component.set('v.columnsTestsResults', [
            { label: 'Class', fieldName: 'Class', type: 'text' },
            { label: 'Method', fieldName: 'MethodName', type: 'text' },
            { label: 'Message', fieldName: 'Message', type: 'text', wrapText: true},
            { label: 'RunTime (s)', fieldName: 'RunTime', type: 'text' },
            { label: 'Last Modified Date', fieldName: 'LastModifiedDate', type: 'date', wrapText: true,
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
            { label: 'Last Modified By', fieldName: 'LastModifiedBy', type: 'text' },
            
            
        ]);
        
        const action = component.get(method);
        action.setParams({
            testRunResultId: testRunResultId
        });
        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                const records = response.getReturnValue();
                records.forEach(function(record){
                    record.Id = record.Id;
                    record.Class = record.ApexClass.Name;
                    record.LastModifiedDate = record.ApexClass.LastModifiedDate;
                    record.LastModifiedBy = record.ApexClass.LastModifiedBy.Name;
                    record.TestDate = record.TestTimestamp ;
                    record.Outcome  = record.Outcome ;
                    if(!record.RunTime) record.RunTime = '0';
                    else record.RunTime  = '~ '+Math.round(record.RunTime / 1000) ;
                });
                component.set('v.selectedTestResultId', testRunResultId);
                component.set('v.showTestResultDetails', true);
                component.set('v.dataTestsResults', records);

            }else {
                console.error(" Error: " + JSON.stringify(response.getError()));
            }
            
        });
        $A.enqueueAction(action);
    },
    
    doExecuteTests : function(component, event, helper, callback) {
        const action = component.get("c.executeTests");
        action.setCallback(this, function(response) {
            if(callback) callback();
            const state = response.getState();
            if (state === "SUCCESS") {
                const result = response.getReturnValue();
                console.info(result);                
                helper.showInfoToast(component,event,helper, 'Tests enqueued to be executed soon');	
                helper.loadTestsResultsSummary(component);
            }else {
                const message = JSON.stringify(response.getError());
                console.error('error executing tests',response.getError());
                helper.showNoticeError(component, event, helper, message);
            }
            
        });
        $A.enqueueAction(action);
    },
    
    doScheduleCronJob : function(component, event, helper) {
        const action = component.get("c.scheduleCronJob");
      
        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                const result = response.getReturnValue();
                console.info(result);                
                helper.showInfoToast(component,event,helper, 'Cron job created');	
                helper.loadCronJobInfo(component);
            }else {
                const message = JSON.stringify(response.getError());
                console.error(" Error: " + message);
                helper.showNoticeError(component, event, helper, message);
            }
            
        });
        $A.enqueueAction(action);
    },
    
    showInfoToast : function(component, event, helper, message) {
        component.find('notifLib').showToast({
            "title": "Done",
            "variant": "success",
            "message": message
        });
    },
    
    showNoticeError : function(component, event, helper, message) {
        component.find('notifLib').showNotice({
            "variant": "error",
            "header": "Error executing tests",
            "message": message,
        });
    }
})