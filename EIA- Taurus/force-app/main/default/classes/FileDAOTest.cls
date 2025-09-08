@isTest(IsParallel=true)
public class FileDAOTest {
	@isTest
	static void getArticleFilesOk() {
		List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
		Id kavID = articles.get(0).Id;

		ContentVersion document = TestDataFactory.createContentVersion('File 1');

		ContentVersion fullDocument = [
			SELECT ContentDocumentId
			FROM ContentVersion
			WHERE Id = :document.Id
		];

		ContentDocumentLink documentLink = TestDataFactory.createContentDocumentLinkForArticle(
			kavID,
			fullDocument.ContentDocumentId
		);

		FileDAO dao = new FileDAO();
		List<ContentDocumentLink> documentLinks = dao.getArticleFiles(kavID);

		System.assertEquals(1, documentLinks.size());
		System.assertEquals(fullDocument.ContentDocumentId, documentLinks.get(0).ContentDocumentId);
		System.assertEquals(kavID, documentLinks.get(0).LinkedEntityId);
	}

	@isTest
	static void getContentVersionOk() {
		List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
		Id kavID = articles.get(0).Id;

		ContentVersion document = TestDataFactory.createContentVersion('File 1');

		ContentVersion fullDocument = [
			SELECT ContentDocumentId
			FROM ContentVersion
			WHERE Id = :document.Id
		];

		FileDAO dao = new FileDAO();
		ContentVersion resultDocument = dao.getContentVersion(fullDocument.ContentDocumentId);

		System.assertEquals(document.Title, resultDocument.Title);
		System.assertEquals(String.valueOf(document.VersionData), String.valueOf(resultDocument.VersionData));
	}

	@isTest
	static void deleteFile() {
		//Coverage for delete contentDocument Trigger

		List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
		Id kavID = articles.get(0).Id;

		ContentVersion document = TestDataFactory.createContentVersion('File 1');

		ContentVersion fullDocument = [
			SELECT ContentDocumentId
			FROM ContentVersion
			WHERE Id = :document.Id
		];

		ContentDocumentLink documentLink = TestDataFactory.createContentDocumentLinkForArticle(
			kavID,
			fullDocument.ContentDocumentId
		);

		TestDataFactory.deleteContentDocumentLink(documentLink.Id);
	}
}