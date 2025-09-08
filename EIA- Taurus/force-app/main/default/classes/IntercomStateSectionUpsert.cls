public with sharing class IntercomStateSectionUpsert implements SideEffect {
  @testVisible
  private IntercomSectionMappingDAO intercomSectionMappingDAO = new IntercomSectionMappingDAO();

  @testVisible
  private IntercomSectionMapping__c intercomSectionMapping = new IntercomSectionMapping__c();

  @testVisible
  private LogHelper logHelperInstance = new LogHelper();

  public IntercomStateSectionUpsert() {
  }

  public IntercomStateSectionUpsert(
    IntercomSectionMappingDAO sectionMappingDAO,
    IntercomSectionMapping__c sectionMapping
  ) {
    intercomSectionMappingDAO = sectionMappingDAO;
    intercomSectionMapping = sectionMapping;
    logHelperInstance.addLog(
      'IntercomStateSectionUpsert',
      'constructor',
      'sectionMapping: ' + sectionMapping
    );
  }

  public void operate() {
    intercomSectionMappingDAO.upsertSectionMapping(intercomSectionMapping);
  }
}