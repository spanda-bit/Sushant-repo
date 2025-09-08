@isTest
public class CategoryServiceMock implements StubProvider {
  public Long getCategoryIdResponse;
  public Long getSectionIdResponse;
  public CategoryService.Categorization getCategorizationResponse;
  public List<ZendeskArticle> articles;
  public Integer updateArticlePostionCalledCount = 0;
  public List<SectionMapping__c> sectionMappings = new List<SectionMapping__c>();
  public Integer upsertSectionMappingsCallCount = 0;
  public Integer deleteSectionMappingsCallCount = 0;
  public List<CategoryService.Categorization> getAllCategorizationsResponse;
  public List<DescribeDataCategoryGroupStructureResult> describeCategoryStructureResultResponse = new List<DescribeDataCategoryGroupStructureResult>();
  public CategoryService.DeleteSectionsResponse deleteSectionResponse;
  public Boolean checkArticleCategories;
  public Boolean returnGenericException = false;
  public Boolean returnGPUserException = false;
  public String gpUserExceptionMessage = '';
  public Integer reorderCategoryCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof CategoryService) {
      if (returnGenericException) {
        throw new NullPointerException();
      }
      if (returnGPUserException) {
        throw new GPUserException(gpUserExceptionMessage);
      }
      if (stubbedMethodName == 'setOAuthToken') {
        return null;
      }
      if (stubbedMethodName == 'setUser') {
        return null;
      }
      if (stubbedMethodName == 'getCategoryId') {
        return getCategoryIdResponse;
      }
      if (stubbedMethodName == 'getSectionId') {
        return getSectionIdResponse;
      }
      if (stubbedMethodName == 'getAllCategorizations') {
        return getAllCategorizationsResponse;
      }
      if (stubbedMethodName == 'describeCategoryStructureResult') {
        return describeCategoryStructureResultResponse;
      }
      if (stubbedMethodName == 'getCategorizationsForArticle') {
        return new List<CategoryService.Categorization>{
          getCategorizationResponse
        };
      }
      if (stubbedMethodName == 'listForSection') {
        return articles;
      }
      if (stubbedMethodName == 'updateArticlePosition') {
        updateArticlePostionCalledCount++;
        return null;
      }
      if (stubbedMethodName == 'updateCategoriesForArticle') {
        return sectionMappings;
      }
      if (stubbedMethodName == 'upsertSectionMappings') {
        upsertSectionMappingsCallCount++;
        return null;
      }
      if (stubbedMethodName == 'deleteSectionMappings') {
        deleteSectionMappingsCallCount++;
        return null;
      }
      if (stubbedMethodName == 'articleHasExternalCategories') {
        return true;
      }
      if (stubbedMethodName == 'deleteSections') {
        return deleteSectionResponse;
      }
      if (stubbedMethodName == 'checkArticleCategories') {
        return checkArticleCategories;
      }
      if (stubbedMethodName == 'reorderCategories') {
        reorderCategoryCalls++;
        return null;
      }
      return null;
    } else {
      return null;
    }
  }
}