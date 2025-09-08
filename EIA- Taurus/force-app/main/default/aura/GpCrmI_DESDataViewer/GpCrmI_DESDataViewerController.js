({
    doInit : function(component, event, helper) {
        const recordId = component.get("v.recordId");
        helper.loadRelatedRecords(component, recordId, 'c.doGetMeetings', 'v.meetings');
        helper.loadRelatedRecords(component, recordId, 'c.doGetProposals', 'v.proposals');
        helper.loadRelatedRecords(component, recordId, 'c.doGetQuestions', 'v.questions');
        helper.loadRelatedRecords(component, recordId, 'c.doGetDesLeads', 'v.desLeads');
    },
    
    recordUpdated : function(component, event, helper) {
        console.info('lead record updated');
    }


 
})