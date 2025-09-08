@isTest
public class SideEffectFactoryMock implements System.StubProvider {
  public Integer intercomStateArticleDeleteCalls = 0;
  public Integer intercomStateArticleInsertCalls = 0;
  public Integer intercomStateArticleUpdateCalls = 0;
  public Integer intercomStateSectionDeleteCalls = 0;
  public Integer intercomStateSectionUpsertCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    Type returnType,
    List<Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof SideEffectFactory) {
      if (stubbedMethodName == 'getSideEffect') {
        
        if (listOfParamTypes.size() == 0) {
          return null;
        }
        // Enums.SideEffectType sideEffectType = (Enums.SideEffectType) listOfParamTypes.get(0);
        if (listOfArgs[0] == Enums.SideEffectType.INTERCOM_STATE_ARTICLE_DELETE) {
          intercomStateArticleDeleteCalls++;
        }
        if (listOfArgs[0] == Enums.SideEffectType.INTERCOM_STATE_ARTICLE_INSERT) {
          intercomStateArticleInsertCalls++;
        }
        if (listOfArgs[0] == Enums.SideEffectType.INTERCOM_STATE_ARTICLE_UPDATE) {
          intercomStateArticleUpdateCalls++;
        }
        if (listOfArgs[0] == Enums.SideEffectType.INTERCOM_STATE_SECTION_DELETE) {
          intercomStateSectionDeleteCalls++;
        }
        if (listOfArgs[0] == Enums.SideEffectType.INTERCOM_STATE_SECTION_UPSERT) {
          intercomStateSectionUpsertCalls++;
        }
        return null;
      }
      return null;
    } else
      return null;
  }
}