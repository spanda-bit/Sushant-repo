public class UserTriggerHandler {
    
    public static void addPermissionSet(List<User> newUsers){
        
        List<PermissionSetAssignment> PSAToInsert = new List<PermissionSetAssignment>();
        List<PermissionSet> PSList = [SELECT Id FROM PermissionSet WHERE Name = 'NCA_fields'
                                      OR Name = 'SFDC2GP'
                                      OR Name = 'myDynPro_Pack'
                                      OR Name = 'Knowledge_Read_Only'
                                      OR Name = 'GP CLM Fields'
                                      OR Name = 'GP Contract Agreement'];
        
        for(User usrItem : newUsers){
            User usrLicense = [SELECT Profile.UserLicense.Name FROM User WHERE Id = :usrItem.Id];
            
            //Only users with Salesforce license will get the permission sets assigned
            if(usrLicense.Profile.UserLicense.Name == 'Salesforce'){
                system.debug('Inside permission set assignment');
                for(PermissionSet psItem : PSList){
                    PermissionSetAssignment newPSA = new PermissionSetAssignment(
                        PermissionSetId = psItem.Id,
                        AssigneeId = usrItem.Id
                    );
                    
                    //insert newPSA;
                    PSAToInsert.add(newPSA);
                }
            }
        }
        
        if(PSAToInsert.size()>0){
            insert PSAToInsert;
        }
    }
    
   
    /*changes related to EIA-3559 start*/
    public static void beforeInsert(List<User> newUserList,String action) {
        handleDelegatedApproverAssingment(newUserList, new Map<Id, User>(),action);
    }
    public static void beforeUpdate(List<User> newUserList, Map<Id, User> oldUserMap, String action) {
        handleDelegatedApproverAssingment(newUserList, oldUserMap, action);
    }
    public static void handleDelegatedApproverAssingment(List<User> userList, Map<Id, User> oldUserMap,String action) {
        List<String> delegatedApproverIds = new List<String>();
        for(User userRecord:userList){
            if(userRecord.DelegatedApproverId != null){
                delegatedApproverIds.add(userRecord.DelegatedApproverId);
            }            
        }
        if(delegatedApproverIds.size() > 0){
            Map<Id,User> delegatedApproversMap = new Map<Id,User>([SELECT Id, Approver_Level__c from User where Id IN :delegatedApproverIds]);
            for(User userRecord:userList){
                if(delegatedApproversMap.keySet().contains(userRecord.DelegatedApproverId) && action == 'insert'){
                    if(userRecord.Approver_Level__c != delegatedApproversMap.get(userRecord.DelegatedApproverId).Approver_Level__c){
                        userRecord.Approver_Level__c.addError(System.Label.delegatedApproverAssignmentMSG);
                    }
                }
                else if(delegatedApproversMap.keySet().contains(userRecord.DelegatedApproverId) && action == 'update'){
                    if(userRecord.DelegatedApproverId != oldUserMap.get(userRecord.Id).DelegatedApproverId && userRecord.Approver_Level__c != delegatedApproversMap.get(userRecord.DelegatedApproverId).Approver_Level__c){
                        userRecord.Approver_Level__c.addError(System.Label.delegatedApproverAssignmentMSG);
                    }
                }
            }
        }
    }
    /*changes related to EIA-3559 end*/
}