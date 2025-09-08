@isTest(IsParallel=true)
public class SectionMappingDAOTest {
    @isTest
    static void findSectionMappingByNameOk() {
        SectionMapping__c mapping = TestDataFactory.createSectionMapping(
            'Test Section',
            'testSectionId'
        );
        
        SectionMappingDAO dao = new SectionMappingDAO();
        SectionMapping__c returnMapping = dao.findSectionMappingByName(
            mapping.SectionName__c
        );
        
        System.assertEquals(mapping.SectionName__c, returnMapping.SectionName__c);
        System.assertEquals(
            mapping.ZendeskSectionId__c,
            returnMapping.ZendeskSectionId__c
        );
    }
    
    @isTest
    static void upsertSectionMappingInsert() {
        SectionMapping__c mapping = new SectionMapping__c();
        mapping.SectionName__c = 'Test Section';
        mapping.ZendeskSectionId__c = 'testZendeskSectionId';
        Map<String, SectionMapping__c> mapOfSectionNameAndSectionMapingRec = new Map<String, SectionMapping__c>{'Test Section1' =>mapping};
            SectionMappingDAO dao = new SectionMappingDAO();
        dao.upsertSectionMapping(mapping,mapOfSectionNameAndSectionMapingRec,null);
        
        List<SectionMapping__c> sectionMappingList = [
            SELECT Id
            FROM SectionMapping__c
            WHERE SectionName__c = 'Test Section'
        ];
        
        System.assertEquals(1, sectionMappingList.size());
    }
    
    @isTest
    static void upsertSectionMappingUpdate() {
        SectionMapping__c mapping = TestDataFactory.createSectionMapping(
            'Test Section',
            'testZendeskSectionId'
        );
        
        mapping.ZendeskSectionId__c = 'testZendeskSectionId2';
        Map<String, SectionMapping__c> mapOfSectionNameAndSectionMapingRec = new Map<String, SectionMapping__c>{'Test Section' =>mapping};
            SectionMappingDAO dao = new SectionMappingDAO();
        dao.upsertSectionMapping(mapping,mapOfSectionNameAndSectionMapingRec,null);
        
        SectionMapping__c sectionMapping = [
            SELECT ZendeskSectionId__c
            FROM SectionMapping__c
            WHERE SectionName__c = 'Test Section'
        ];
        
        System.assertEquals(
            'testZendeskSectionId2',
            sectionMapping.ZendeskSectionId__c
        );
    }
    @isTest
    static void upsertSubSectionMappingUpdate() {       
        SectionMapping__c mapping = new SectionMapping__c();
        mapping.SectionName__c = 'Test Section';
        mapping.SubSectionName__c = 'Test Sub Section';
        mapping.ZendeskSectionId__c = 'testZendeskSectionId2';
        insert mapping;
        Map<String, SectionMapping__c> mapOfSectionNameAndSectionMapingRec = new Map<String, SectionMapping__c>{'Test Sub Section' =>mapping};
            SectionMappingDAO dao = new SectionMappingDAO();
        Test.StartTest();
        dao.upsertSectionMapping(mapping,null,mapOfSectionNameAndSectionMapingRec);
        Test.StopTest();
        SectionMapping__c sectionMapping = [
            SELECT ZendeskSectionId__c
            FROM SectionMapping__c
            WHERE SectionName__c = 'Test Section'
        ];
        
        System.assertEquals(
            'testZendeskSectionId2',
            sectionMapping.ZendeskSectionId__c
        );
    }
    
    @isTest
    static void upsertSubSectionMappingUpdate1() {       
        SectionMapping__c mapping = new SectionMapping__c();
        mapping.SectionName__c = 'Test Section';
        mapping.SubSectionName__c = 'Test Sub Section';
        mapping.ZendeskSectionId__c = 'testZendeskSectionId2';
        insert mapping;
        SectionMapping__c mapping1 = new SectionMapping__c();
        mapping1.SectionName__c = 'Test Section1';
        mapping1.SubSectionName__c = 'Test Sub Section';
        mapping1.ZendeskSectionId__c = 'testZendeskSectionId2';
        
        Map<String, SectionMapping__c> mapOfSectionNameAndSectionMapingRec = new Map<String, SectionMapping__c>{'Test Sub Section' =>mapping};
            SectionMappingDAO dao = new SectionMappingDAO();
        Test.StartTest();
        dao.upsertSectionMapping(mapping1,null,mapOfSectionNameAndSectionMapingRec);
        Test.StopTest();       
    }
    
    @isTest
    static void deleteSectionMappingOK() {
        SectionMapping__c mapping = TestDataFactory.createSectionMapping(
            'Test Section',
            'testZendeskSectionId'
        );
        
        SectionMappingDAO dao = new SectionMappingDAO();
        dao.deleteSectionMapping(mapping);
        
        List<SectionMapping__c> sectionMappingList = [
            SELECT ZendeskSectionId__c
            FROM SectionMapping__c
            WHERE SectionName__c = 'Test Section'
        ];
        
        System.assertEquals(0, sectionMappingList.size());
    }
    
    @isTest
    static void getAllSectionMappingsOk() {
        SectionMapping__c mapping = TestDataFactory.createSectionMapping(
            'Test Section',
            'testZendeskSectionId'
        );
        
        SectionMapping__c mapping2 = TestDataFactory.createSectionMapping(
            'Test Section 2',
            'testZendeskSectionId2'
        );
        
        SectionMappingDAO dao = new SectionMappingDAO();
        List<SectionMapping__c> sectionMappingList = dao.getAllSectionMappings();
        
        System.assertEquals(2, sectionMappingList.size());
    }
}