public class LessonlyResourcesController {

    @AuraEnabled
    public static List<LessonlyResource> retrieveResources(Id knowledgeRecordId){
        //Get the custom field Lessonly_Resources__c
        Knowledge__kav kavRecord = [SELECT Lessonly_Resources__c FROM Knowledge__kav WHERE Id =:knowledgeRecordId];
        
        //Split the text into a list of values based on CSV format
        String customField = kavRecord.Lessonly_Resources__c;
        if(customField != null){
            List<String> customFieldRows = customField.split('\n');
            List<LessonlyResource> resources = new List<LessonlyResource>();
            
            for(String row : customFieldRows){
                String[] values = row.split(',');
                resources.add(new LessonlyResource(values[0],values[1]));
            }
            
            return resources;
        } else {
            return null;
        }
    }
    
    @AuraEnabled
    public static Boolean isDraft(Id knowledgeRecordId){
        Knowledge__kav kavRecord = [SELECT PublishStatus FROM Knowledge__kav WHERE Id =:knowledgeRecordId];
        return kavRecord.PublishStatus == 'Draft' ? true : false;
    }
    
    @AuraEnabled
    public static void updateResources(Id knowledgeRecordId, List<LessonlyResource> relatedResources){
        //Get the custom field Lessonly_Resources__c
        Knowledge__kav kavRecord = [SELECT Lessonly_Resources__c FROM Knowledge__kav WHERE Id =:knowledgeRecordId];
        
        List<String> updatedFieldRows = new List<String>();
        
        for(LessonlyResource item : relatedResources){
            String aux = item.title + ',' + item.url;
            updatedFieldRows.add(aux);
        }
        
        String updatedField = string.join(updatedFieldRows,'\n');
        kavRecord.Lessonly_Resources__c = updatedField;
        
        update kavRecord;
    }
    
    public class LessonlyResource{
        @AuraEnabled
        public String title {get;set;}
        @auraEnabled
        public String url {get;set;}
        
        public LessonlyResource(){
            
        }
        
        public LessonlyResource(String title, String url) {
            this.title = title;
            this.url = url;
        }
    }
}