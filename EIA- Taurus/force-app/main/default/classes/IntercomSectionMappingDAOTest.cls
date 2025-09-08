@isTest(IsParallel=true)
public class IntercomSectionMappingDAOTest {
    @isTest
    static void findSectionMappingByNameOk() {
        IntercomSectionMapping__c mapping = TestDataFactory.createIntercomSectionMapping(
            'Test Section',
            'testSectionId'
        );
        
        IntercomSectionMappingDAO dao = new IntercomSectionMappingDAO();
        IntercomSectionMapping__c returnMapping = dao.findSectionMappingByName(
            mapping.SectionName__c
        );
        
        System.assertEquals(mapping.SectionName__c, returnMapping.SectionName__c);
        System.assertEquals(
            mapping.IntercomSectionId__c,
            returnMapping.IntercomSectionId__c
        );
    }
    
    @isTest
    static void findSubSectionMappingByNameOk() {
        IntercomSectionMapping__c mapping = new IntercomSectionMapping__c();
        mapping.SectionName__c = 'Test Section';
        mapping.SubSectionName__c = 'Test Sub Section';
        mapping.IntercomSectionId__c = '11';        
        insert mapping;
        
        IntercomSectionMappingDAO dao = new IntercomSectionMappingDAO();
        Test.startTest();
        IntercomSectionMapping__c returnMapping = dao.findSubSectionMappingByName(
            mapping.SubSectionName__c
        );
        Test.stopTest();
        
        System.assertEquals(mapping.SubSectionName__c, returnMapping.SubSectionName__c);       
    }  
    
    @isTest
    static void getAllSectionMappingsOk() {
        IntercomSectionMapping__c mapping = TestDataFactory.createIntercomSectionMapping(
            'Test Section',
            'testIntercomSectionId'
        );
        
        IntercomSectionMapping__c mapping2 = TestDataFactory.createIntercomSectionMapping(
            'Test Section 2',
            'testIntercomSectionId2'
        );
        
        IntercomSectionMappingDAO dao = new IntercomSectionMappingDAO();
        List<IntercomSectionMapping__c> sectionMappingList = dao.getAllSectionMappings();
        
        System.assertEquals(2, sectionMappingList.size());
    }
    
    @isTest
    static void upsertSectionMappingInsert() {
        IntercomSectionMapping__c mapping = new IntercomSectionMapping__c();
        mapping.SectionName__c = 'Test Section';
        mapping.IntercomSectionId__c = 'testIntercomSectionId';
        
        IntercomSectionMappingDAO dao = new IntercomSectionMappingDAO();
        dao.upsertSectionMapping(mapping);
        
        List<IntercomSectionMapping__c> sectionMappingList = [
            SELECT Id
            FROM IntercomSectionMapping__c
            WHERE SectionName__c = 'Test Section'
        ];
        
        System.assertEquals(1, sectionMappingList.size());
    }
    
    @isTest
    static void upsertSectionMappingUpdate() {
        IntercomSectionMapping__c mapping = TestDataFactory.createIntercomSectionMapping(
            'Test Section',
            'testIntercomSectionId'
        );
        
        mapping.IntercomSectionId__c = 'testIntercomSectionId2';
        
        IntercomSectionMappingDAO dao = new IntercomSectionMappingDAO();
        dao.upsertSectionMapping(mapping);
        
        IntercomSectionMapping__c sectionMapping = [
            SELECT IntercomSectionId__c
            FROM IntercomSectionMapping__c
            WHERE SectionName__c = 'Test Section'
        ];
        
        System.assertEquals(
            'testIntercomSectionId2',
            sectionMapping.IntercomSectionId__c
        );
    }
    
    @isTest
    static void upsertSectionMappingUpdateTest() {
        
        IntercomSectionMapping__c mapping = new IntercomSectionMapping__c(SectionName__c =  'Test Section',
                                                                          IntercomSectionId__c = 'testIntercomSectionId',
                                                                          IntercomSubSectionId__c = 'testIntercomSectionId2',
                                                                          SubSectionName__c = 'Test Section Sub');
        insert mapping;
        IntercomSectionMapping__c mapping1 = new IntercomSectionMapping__c(SectionName__c =  'Test Section1',
                                                                           IntercomSectionId__c = 'testIntercomSectionId',
                                                                           IntercomSubSectionId__c = 'testIntercomSectionId2',
                                                                           SubSectionName__c = 'Test Section Sub');
        IntercomSectionMappingDAO dao = new IntercomSectionMappingDAO();
        dao.upsertSectionMapping(mapping1);    
    }
    
    @isTest
    static void deleteSectionMappingOK() {
        IntercomSectionMapping__c mapping = TestDataFactory.createIntercomSectionMapping(
            'Test Section',
            'testIntercomSectionId'
        );
        
        IntercomSectionMappingDAO dao = new IntercomSectionMappingDAO();
        dao.deleteSectionMapping(mapping);
        
        List<IntercomSectionMapping__c> sectionMappingList = [
            SELECT IntercomSectionId__c
            FROM IntercomSectionMapping__c
            WHERE SectionName__c = 'Test Section'
        ];
        
        System.assertEquals(0, sectionMappingList.size());
    }
}