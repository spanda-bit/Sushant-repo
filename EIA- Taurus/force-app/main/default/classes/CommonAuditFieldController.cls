/*****************
@Author : Usman shaik
@Createddate : 1-9-2024
@params : none
@Describsion : This apex class handles the Custom audit for any Sobject type
***********************/

public class CommonAuditFieldController { 
     
/*****************
@Author : Usman shaik
@Createddate : 1-9-2024
@params : Sobject
@Describsion : This method fetch the list of fields to be track per object handles 
*********************/

    public static Map<String, List<String>> fetchMetaDataRecords(String objName){
        // Get all metadata records that define fields to audit
        List<Common_Audit_Table__mdt> auditFields = [SELECT SObject_Name__c , Field_API_Name__c, ShouldBeAudit__c 
                                                       FROM Common_Audit_Table__mdt
                                                       WHERE ShouldBeAudit__c = true AND SObject_Name__c=:objName];
        // preparing map of  object and fields
        Map<String, List<String>>  objectFieldMap = new Map<String, List<String>>();
    for (Common_Audit_Table__mdt mdt : auditFields) {
        if (!objectFieldMap.containsKey(mdt.SObject_Name__c)) {
            objectFieldMap.put(mdt.SObject_Name__c, new List<String>());
        }
        objectFieldMap.get(mdt.SObject_Name__c).add(mdt.Field_API_Name__c);
    }
       return  objectFieldMap;
    }
    
/*****************
@Author : Usman shaik
@Createddate : 1-9-2024
@params : Sobject trigger events
@Describsion : This method handles the audit logic based input vlaus per object  
*********************/
    public static void createAuditTrail(List<SObject> newRecords, Map<Id,SObject> oldRecords, String objName) {
        // Audit insert and update
        Map<String, List<String>> objectFieldMap = fetchMetaDataRecords(objName);

        Set<String> ids = new Set<String>();
        for (SObject record : newRecords) {
            ids.add(record.Id);
        }
        List<sObject> results  = new List<sObject>();
        Set<String> fieldNames = new Set<String>();
        if(objectFieldMap.size()>0){
       
        String queryString = 'SELECT ';
        for (String fieldName : objectFieldMap.get(objName)) {
            fieldNames.add(fieldName);
        }
        queryString += String.join(fieldNames, ', ');
         
        queryString += ' FROM ' + objName + ' WHERE id IN: ids'; 

        system.debug('Query : '+queryString);

         results = Database.query(queryString);

        system.debug('results>>>>>>>>> '+results);
        }
        List<AuditTrail__c>  auditTrails = new List<AuditTrail__c>();
     if(results.size()>0){
        for (SObject record : results) {

            SObject oldRecord = oldRecords != null ? oldRecords.get(record.Id) : null;
            String objectName = record.getSObjectType().getDescribe().getName();
            String objectLabelName = record.getSObjectType().getDescribe().getLabel();
           
            if (objectFieldMap !=null && objectFieldMap.containsKey(objectName)) {
                for (String fieldName : objectFieldMap.get(objectName)) {

                    Object newValue;
                    Object oldValue;
                    Boolean hasRelationship = false;
                    List<String> keys = new List<String>();
                    if(fieldName !=null && fieldName.contains('.')){
                        keys = fieldName.split('\\.');
                        string keynew = keys[0].replace('__r','__c');
                        newValue = record.get(keynew) !=null ? record.get(keynew): null ;
                        oldValue = (oldRecord != null && oldRecord.get(keynew) !=null ) ? oldRecord.get(keynew) : null;   
                        system.debug('newValue>>>>>>>>>>'+newValue + '>>>'+oldValue);
                        hasRelationship = true;
                        
                    }else{
                        newValue = record.get(fieldName);
                        oldValue = oldRecord != null ? oldRecord.get(fieldName) : null;       
                    }                
                    if (newValue != oldValue && (newValue == null || !newValue.equals(oldValue))) {
                        AuditTrail__c audit = new AuditTrail__c();
                        if(!Test.isRunningTest())
                        audit.Action__c = Trigger.isInsert ? 'Create' : 'Update';
                        audit.ObjectName__c = objectName;
                        audit.RecordId__c = record.Id;
                        audit.FieldName__c = fieldName;
                        audit.ObjectLabelName__c = objectLabelName;
                        /*if(objectName == 'Task'){
                         audit.Assign_To__c = (ID)(record.get(fieldName));
                         audit.Account__c = (ID)(record.get(fieldName));
                        }
                        if(objectName == 'Cadence_Member__c'){
                            audit.Cadence__c = (ID)(record.get(fieldName));
                            audit.Cadence_Step__c = (ID)(record.get(fieldName));
                            audit.Account__c = (ID)(record.get(fieldName));
                           }
                         if(objectName == 'Churn_Risk_Survey__c')
                          
						  audit.Churn_Risk_Survey__c = (ID)record.Id;
                        */
                        //Adoption Object fields
                         if(objectName == 'Customer_Adoption__c'){
                            //audit.Stage__c  = fieldName;
                            //audit.Account__c = (ID)(record.get(fieldName));
                            audit.CNA_Adoption__c = (ID)record.Id;
                           }
                        
                        if(hasRelationship){
                            audit.NewValue__c  = record.getSObject(keys[0]) !=null ?  string.valueof(record.getSObject(keys[0]).get(keys[1].toString())) : null ;

                            Map<String,Schema.SObjectField> mfields = record.getSObjectType().getDescribe().fields.getMap();
                            Schema.DescribeFieldResult fieldResult = mfields.get(keys[0].replace('__r','__c')).getDescribe();
                             
                            audit.Field_Label_Name__c = fieldResult.getLabel();

                        }else{
                            audit.NewValue__c = newValue != null ? string.valueof(newValue.toString()) : null;
                            audit.OldValue__c = oldValue != null ? string.valueof(oldValue.toString()) : null;
                            
                            Map<String,Schema.SObjectField> mfields = record.getSObjectType().getDescribe().fields.getMap();
                            Schema.DescribeFieldResult fieldResult = mfields.get(fieldName).getDescribe();
                             
                            audit.Field_Label_Name__c = fieldResult.getLabel();
                        }
                        
                        audit.Modified_By__c  = UserInfo.getUserId();
                        audit.Modified_Date__c = DateTime.now();
                         
                        //audit.Created_By__c  =   string.valueof(record.get('CreatedById'));//UserInfo.getUserId();//string.valueof(record.getSObject('CreatedByID').get('Name')); //string.valueof(record.getSObject('CreatedBy.Name'));
                        //audit.Created_Date__c =  DateTime.ValueOf(record.get('Createddate'));
                       
                        auditTrails.add(audit);
                    }
                }
            }
        }
    }
        if (!auditTrails.isEmpty()) {
        insert auditTrails;
    }
    //}
    }
    
 /*****************
    @Author : Usman shaik
    @Createddate : 1-9-2024
    @params : Sobject delete trigger events
    @Describsion : This method handles the audit logic based input vlaus per object  
*********************/

    public static void createAuditTrail(Map<Id,SObject> oldRecords, String objName) {
        Map<String, List<String>> objectFieldMap = fetchMetaDataRecords(objName);
        List<AuditTrail__c>  auditTrails = new List<AuditTrail__c>();
        //if (Trigger.isDelete) {
        for (SObject record : oldRecords.values()) {
            String objectName = record.getSObjectType().getDescribe().getName();
           
            if (objectFieldMap.containsKey(objectName)) {
                for (String fieldName : objectFieldMap.get(objectName)) {
                    Object oldValue = record.get(fieldName);
                   
                    if (oldValue != null) {
                        AuditTrail__c audit = new AuditTrail__c();
                        audit.Action__c = 'Delete';
                        audit.ObjectName__c = objectName;
                        audit.RecordId__c = record.Id;
                        audit.FieldName__c = fieldName;
                        audit.OldValue__c = oldValue.toString();
                        audit.Modified_By__c  = UserInfo.getUserId();
                        audit.Modified_Date__c  = DateTime.now();
                        //audit.Created_By__c  =  string.valueof(record.get('CreatedById'));
                        //audit.Created_Date__c =   DateTime.ValueOf(record.get('Createddate'));
                       
                        auditTrails.add(audit); 
                    }
                }
            }
        }
        if (!auditTrails.isEmpty()) {
        insert auditTrails;
    }
    //}
   
    }


}