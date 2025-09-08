@isTest(IsParallel=true)
public class LessonlyResourcesControllerTest {
    
    static testMethod void retrieveResourcesTest(){
        test.startTest();
        //Test retrieveResources method not null resources
        Knowledge__kav draftRecordNotNullResources = new Knowledge__kav(
            Title = 'Test draft not null',
            UrlName = 'Test-draft-not-null',
            Lessonly_Resources__c = 'Google,https://www.google.com/\nFacebook,https:/www.facebok.com'
        );
        insert draftRecordNotNullResources;
        String draftRecordNotNullResourcesId = draftRecordNotNullResources.Id;
        
        List<LessonlyResourcesController.LessonlyResource> draftTestResources = LessonlyResourcesController.retrieveResources(draftRecordNotNullResourcesId);
        
        List<String> draftTestFieldRows = new List<String>();
        
        for(LessonlyResourcesController.LessonlyResource item : draftTestResources){
            String aux = item.title + ',' + item.url;
            draftTestFieldRows.add(aux);
        }
        
        String draftTestField = string.join(draftTestFieldRows,'\n');
        
        system.assertEquals(draftRecordNotNullResources.Lessonly_Resources__c, draftTestField);
        
        //Test retrieveResources method null resources
        Knowledge__kav publishedRecordNotNullResources = new Knowledge__kav(
            Title = 'Test draft null',
            UrlName = 'Test-draft-null'
        );
        insert publishedRecordNotNullResources;
        String publishedRecordNotNullResourcesId = publishedRecordNotNullResources.Id;
        
        List<LessonlyResourcesController.LessonlyResource> publishedTestResources = LessonlyResourcesController.retrieveResources(publishedRecordNotNullResourcesId);
        
        List<String> publishedTestFieldRows = new List<String>();
        
        system.assertEquals(null, publishedTestResources);
        
        test.stopTest();
    }
    
    static testMethod void isDraftTest(){
        test.startTest();
        //Test isDraft method true
        Knowledge__kav draftRecord = new Knowledge__kav(
            Title = 'Test draft true',
            UrlName = 'Test-draft-true',
            Lessonly_Resources__c = 'Google,https://www.google.com/\nFacebook,https:/www.facebok.com'
        );
        insert draftRecord;
        String draftRecordId = draftRecord.Id;
        
        Boolean isDraftRecord1 = LessonlyResourcesController.isDraft(draftRecordId);
        
        system.assertEquals(true, isDraftRecord1);
        
        //Test isDraft method false
        Knowledge__kav draftFalseRecord = new Knowledge__kav(
            Title = 'Test draft false',
            UrlName = 'Test-draft-false',
            Lessonly_Resources__c = 'Google,https://www.google.com/\nFacebook,https:/www.facebok.com'
        );
        insert draftFalseRecord;
        String draftFalseRecordId = draftFalseRecord.Id;
        Knowledge__kav publishedRecord = [select KnowledgeArticleId from Knowledge__kav where id = :draftFalseRecordId];
        KbManagement.PublishingService.publishArticle(publishedRecord.KnowledgeArticleId, true);
        
        Boolean isDraftRecord2 = LessonlyResourcesController.isDraft(draftFalseRecordId);
        
        system.assertEquals(false, isDraftRecord2);
        
        test.stopTest();
    }
    
    static testMethod void updateResourcesTest(){
        test.startTest();
        //Test updateResources
        Knowledge__kav updateRecord = new Knowledge__kav(
            Title = 'Test update record',
            UrlName = 'Test-update-record',
            Lessonly_Resources__c = 'Google,https://www.google.com/\nFacebook,https:/www.facebok.com'
        );
        insert updateRecord;
        String updateRecordId = updateRecord.Id;
        
        List<LessonlyResourcesController.LessonlyResource> updatedResources = new List<LessonlyResourcesController.LessonlyResource>();
        updatedResources.add(new LessonlyResourcesController.LessonlyResource('Test1','https://www.test1.com/'));
        updatedResources.add(new LessonlyResourcesController.LessonlyResource('Test2','https://www.test2.com/'));
        updatedResources.add(new LessonlyResourcesController.LessonlyResource('Test3','https://www.test3.com/'));
        updatedResources.add(new LessonlyResourcesController.LessonlyResource('Test4','https://www.test4.com/'));
        
        List<String> updatedFieldRows = new List<String>();
        
        for(LessonlyResourcesController.LessonlyResource item : updatedResources){
            String aux = item.title + ',' + item.url;
            updatedFieldRows.add(aux);
        }
        
        String updatedField = string.join(updatedFieldRows,'\n');
        
        LessonlyResourcesController.updateResources(updateRecordId, updatedResources);
        
        Knowledge__kav updatedRecord = [select Lessonly_Resources__c from Knowledge__kav where id = :updateRecordId];
        
        system.assertEquals(updatedField, updatedRecord.Lessonly_Resources__c);
        
        test.stopTest();
    }
    
}