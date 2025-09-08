@isTest(IsParallel=true)
public class ChangeEventDAOTest {
	@isTest
	static void createChangeEventOk() {
		List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);

		ChangeEventDAO dao = new ChangeEventDAO();
		dao.createChangeEvent(articles.get(0).Id, Enums.ChangeEventType.TOPIC);

		List<ChangeEvent__c> changeEventList = [
			SELECT Id
			FROM ChangeEvent__c
			WHERE ArticleVersionId__c = :articles.get(0).Id AND Type__c = :Enums.ChangeEventType.TOPIC.name()
		];

		System.assertEquals(1, changeEventList.size());
	}

	@isTest
	static void getArticleEventCountOk() {
		List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
		TestDataFactory.createChangeEvent(5, articles.get(0), Enums.ChangeEventType.TOPIC);
		TestDataFactory.createChangeEvent(2, articles.get(0), Enums.ChangeEventType.ATTACHMENT);

		ChangeEventDAO dao = new ChangeEventDAO();
		Integer count = dao.getArticleEventCount(articles.get(0).Id, Enums.ChangeEventType.TOPIC);

		System.assertEquals(5, count);
	}

	@isTest
	static void clearAllEventsForArticleOk() {
		List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
		TestDataFactory.createChangeEvent(2, articles.get(0), Enums.ChangeEventType.TOPIC);
		TestDataFactory.createChangeEvent(2, articles.get(0), Enums.ChangeEventType.ATTACHMENT);

		ChangeEventDAO dao = new ChangeEventDAO();
		dao.clearAllEventsForArticle(articles.get(0).Id);

		List<ChangeEvent__c> changeEventList = [
			SELECT Id
			FROM ChangeEvent__c
			WHERE ArticleVersionId__c = :articles.get(0).Id
		];

		System.assertEquals(0, changeEventList.size());
	}
}