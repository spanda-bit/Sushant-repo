public with sharing class IntercomStateSectionDelete implements SideEffect {
  @testVisible
  private IntercomSectionMappingDAO intercomSectionMappingDAO = new IntercomSectionMappingDAO();

  @testVisible
  private IntercomSectionMapping__c intercomSectionMapping = new IntercomSectionMapping__c();

  @testVisible
  private LogHelper logHelperInstance = new LogHelper();

  public IntercomStateSectionDelete() {
  }

  public IntercomStateSectionDelete(
    IntercomSectionMappingDAO sectionMappingDAO,
    IntercomSectionMapping__c sectionMapping
  ) {
    intercomSectionMappingDAO = sectionMappingDAO;
    intercomSectionMapping = sectionMapping;
    logHelperInstance.addLog(
      'IntercomStateSectionDelete',
      'constructor',
      'sectionMapping: ' + sectionMapping
    );
  }

  public void operate() {
    intercomSectionMappingDAO.deleteSectionMapping(intercomSectionMapping);
  }
}