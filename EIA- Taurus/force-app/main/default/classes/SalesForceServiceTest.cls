@isTest(IsParallel=true)
public class SalesForceServiceTest {
  private static ArticleServiceMock articleServiceMock = new ArticleServiceMock();

  private static CategoryServiceMock categoryServiceMock = new CategoryServiceMock();

  private static DataCategoryDAOMock dataCategoryDAOMock = new DataCategoryDAOMock();

  private static Knowledge__kav createTestArticleVersion() {
    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'This is the article\'s title';
    articleVersion.Question__c = 'A very useful question for the company members';
    articleVersion.Answer__c = 'The very well explained answer.';
    articleVersion.UrlName = 'unit-test-article';

    return articleVersion;
  }

  @isTest
  static void getArticleVersionOk() {
    SalesForceService salesForceService = new SalesForceService();

    articleServiceMock.articleVersion = createTestArticleVersion();

    salesForceService.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    System.Test.startTest();
    Knowledge__kav articleVersion = salesForceService.getArticleVersion('ka05Y000001nff4QAA');
    System.Test.stopTest();

    System.assertEquals(articleServiceMock.articleVersion.Title, articleVersion.Title);
    System.assertEquals(articleServiceMock.articleVersion.Question__c, articleVersion.Question__c);
    System.assertEquals(articleServiceMock.articleVersion.Answer__c, articleVersion.Answer__c);
    System.assertEquals(articleServiceMock.articleVersion.UrlName, articleVersion.UrlName);
  }

  @isTest
  static void getCategorizationsOk() {
    SalesForceService salesForceService = new SalesForceService();

    CategoryService.Categorization categorization = new CategoryService.Categorization();
    categorization.categoryLabel = 'categoryLabel';
    categorization.sectionLabel = 'sectionLabel';
    List<CategoryService.Categorization> categorizationsMock = new List<CategoryService.Categorization>{
      categorization
    };
  
    categoryServiceMock.getAllCategorizationsResponse = categorizationsMock;
    salesForceService.categoryService = (CategoryService) Test.createStub(
      categoryService.class,
      categoryServiceMock
    );

    System.Test.startTest();
    List<SalesForceService.Categorization> categorizations = salesForceService.getCategorizations();
    System.Test.stopTest();

    System.assertEquals(1, categorizations.size());
    System.assertEquals(categorization.categoryLabel, categorizations[0].categoryLabel);
    System.assertEquals(categorization.sectionLabel, categorizations[0].sectionLabel);
  }

  @isTest
  static void getArticleCategoriesOk() {
    SalesForceService salesForceService = new SalesForceService();

    Knowledge__DataCategorySelection dataCategoryExternal = new Knowledge__DataCategorySelection();
    dataCategoryExternal.DataCategoryGroupName = salesForceService.EXTERNAL_CATEGORY_NAME;
    dataCategoryExternal.DataCategoryName = 'Welcome_Guide';

    Knowledge__DataCategorySelection dataCategoryInternal = new Knowledge__DataCategorySelection();
    dataCategoryInternal.DataCategoryGroupName = 'Internal';
    dataCategoryInternal.DataCategoryName = 'Welcome_Guide';

    List<Knowledge__DataCategorySelection> dataCategories = new List<Knowledge__DataCategorySelection>{
      dataCategoryExternal,
      dataCategoryInternal
    };

    CategoryService.Categorization categorization = new CategoryService.Categorization();
    categorization.categoryLabel = 'categoryLabel';
    categorization.sectionLabel = 'sectionLabel';

    dataCategoryDAOMock.dataCategoriesToReturn = dataCategories;
    dataCategoryDAOMock.getCategorizationResponse = categorization;
    salesForceService.dataCategoryDao = (DataCategoryDao) Test.createStub(
      dataCategoryDao.class,
      dataCategoryDaoMock
    );

    System.Test.startTest();
    List<SalesForceService.Categorization> categorizations = salesForceService.getArticleCategories('ka05Y000001nff4QAA');
    System.Test.stopTest();

    System.assertEquals(1, categorizations.size());
    System.assertEquals(categorization.categoryLabel, categorizations[0].categoryLabel);
    System.assertEquals(categorization.sectionLabel, categorizations[0].sectionLabel);
  }
}