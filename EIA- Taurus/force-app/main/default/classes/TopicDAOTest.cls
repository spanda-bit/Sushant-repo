@isTest(IsParallel=true)
public class TopicDAOTest {
  @isTest
  static void getArticleTopicsOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Id kavID = articles.get(0).Id;

    TestDataFactory.createTopicForArticle(kavID, 5);

    TopicDAO dao = new TopicDAO();

    List<TopicAssignment> topics = dao.getArticleTopics(kavID);

    System.assertEquals(5, topics.size());
  }

  @isTest
  static void deleteTopicOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Id kavID = articles.get(0).Id;

    List<TopicAssignment> topics = TestDataFactory.createTopicForArticle(
      kavID,
      1
    );

    TestDataFactory.deleteTopicAssignment(topics.get(0).Id);
  }
}