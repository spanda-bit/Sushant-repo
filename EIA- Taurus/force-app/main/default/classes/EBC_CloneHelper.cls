public class EBC_CloneHelper {
    
    @AuraEnabled
    public static Employer_Burden_Component__c cloneEBCLWC(String ebcId){
        // generate & execute a query that includes all fields on the employer burden component
        String query = makeCloningQuery(ebcId);
        Employer_Burden_Component__c original = ((Employer_Burden_Component__c[])Database.query(query))[0];
        // clone the original
        Employer_Burden_Component__c clone = original.clone(false,false,false,false);
        clone.Prior_Employer_Burden_Component_Record__c = original.Id; // assigning the original as the clones prior EBC
        clone.Effective_Date__c = null; // clearing certain fields on the clone
        clone.Expiry_Date__c = null;
        clone.Discontinued__c = false;
        clone.Approval_Status__c = null;
        clone.Cannot_be_Updated__c = false;
        // insert and return the clone
        try {
            insert clone;
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        
        return clone;
    }

    @AuraEnabled
    public static List<String> getObjectFieldNames(){
        Schema.SObjectType targetType = Schema.getGlobalDescribe().get('Employer_Burden_Component__c');
        Map<String, Schema.SObjectField> fieldMap = targetType.getDescribe().fields.getMap();
        List<String> fieldApiNames = new List<String>();
        for (Schema.SObjectField field : fieldMap.values()) {
            fieldApiNames.add(field.getDescribe().getName());
        }
        return fieldApiNames;
    }

    @TestVisible
    private static String makeCloningQuery(String ebcId){
        List<String> fieldApiNames = getObjectFieldNames();
        String query = 'SELECT ';
        for(String fieldName : fieldApiNames){
            query += fieldName +', ';
        }
        query = query.removeEnd(', ');
        query += ' FROM Employer_Burden_Component__c WHERE Id = \''+ebcId+'\'';
        return query;
    }

    // @AuraEnabled
    // public static List<String> getDialogueFieldNames(){
    //  List<String> fieldNames = new List<String>();
    //  List<Schema.FieldSetMember> fields = Schema.SObjectType.Employer_Burden_Component__c.fieldSets.Update_Dialogue_Fields.getFields();
    //  for(Schema.FieldSetMember f : fields) {
    //         fieldNames.add(f.getFieldPath());
    //     }
    //  return fieldNames;
    // }
    
}