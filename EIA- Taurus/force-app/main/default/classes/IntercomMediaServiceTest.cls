@isTest(IsParallel=true)
public class IntercomMediaServiceTest {
  @isTest
  static void replaceLinkedArticlesOk() {
    IntercomMediaService mediaService = new IntercomMediaService();
    
    NamedCredentialsDAO namedCredentialsDAO = new NamedCredentialsDAO();

    // prepare ArticleVersionDAO mock

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Id = 'ka05Y000001npVCQAY';

    ArticleVersionDAOMock articleVersionDAOMock = new ArticleVersionDAOMock();
    articleVersionDAOMock.articleVersionToReturn = articleVersion;

    mediaService.articleVersionDAO = (ArticleVersionDAO) Test.createStub(
      ArticleVersionDAO.class,
      articleVersionDAOMock
    );

    // prepare ArticleSyncDataDAO mock

    List<IntercomArticleSyncData__c> dataList = new List<IntercomArticleSyncData__c>();
    IntercomArticleSyncData__c data = new IntercomArticleSyncData__c();
    data.IntercomArticleId__c = '1234';
    dataList.add(data);

    IntercomArticleSyncDataDAOMock articleSyncDataDAOMock = new IntercomArticleSyncDataDAOMock();
    articleSyncDataDAOMock.findSyncedSyncDataResponse = dataList;

    mediaService.articleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
      IntercomArticleSyncDataDAO.class,
      articleSyncDataDAOMock
    );

    // test

    IntercomArticle originalArticle = new IntercomArticle();
    originalArticle.author_id = '1';
    originalArticle.body = 'Body <a target="_blank" href="/articles/Knowledge/referenced-article">Reference to another article here</a>. More body';
    originalArticle.title = 'Title';

    System.Test.startTest();
    IntercomArticle updatedArticle = mediaService.replaceLinkedArticles(
      originalArticle
    );
    System.Test.stopTest();

    System.assertEquals(
      originalArticle.author_id,
      updatedArticle.author_id,
      'Should be the same author_id'
    );
    System.assertEquals(
      'Body <a target="_blank" href="' + namedCredentialsDAO.getIntercomHelpCenterEndpoint() + '/en/articles/1234">Reference to another article here</a>. More body',
      updatedArticle.body,
      'Should have a replaced body'
    );
    System.assertEquals(
      originalArticle.title,
      updatedArticle.title,
      'Should have the same title'
    );
  }

  @isTest
  static void replaceArticleImagesWithS3OnesOk() {
    IntercomMediaService intercomMediaService = new IntercomMediaService();
    S3AttachmentAPIMock s3AttachmentAPIMock = new S3AttachmentAPIMock();

    intercomMediaService.s3AttachmentAPI = (S3AttachmentAPI) Test.createStub(
      S3AttachmentAPI.class,
      s3AttachmentAPIMock
    );

    IntercomArticle originalArticle = new IntercomArticle();
    originalArticle.author_id = '1';
    originalArticle.body = 'Body <img src="mylink.png" alt="myalt">. More body';
    originalArticle.title = 'Title';

    s3AttachmentAPIMock.uploadFileResponse = 'mynewlink.png';

    System.Test.startTest();
    IntercomArticle updatedArticle = intercomMediaService.replaceArticleImagesWithS3Ones(
      originalArticle
    );
    System.Test.stopTest();

    System.assertEquals(
      originalArticle.author_id,
      updatedArticle.author_id,
      'Should be the same author_id'
    );
    System.assertEquals(
      'Body <img src="mynewlink.png" alt="myalt">. More body',
      updatedArticle.body,
      'Should have a replaced body'
    );
    System.assertEquals(
      originalArticle.title,
      updatedArticle.title,
      'Should have the same title'
    );
  }
}