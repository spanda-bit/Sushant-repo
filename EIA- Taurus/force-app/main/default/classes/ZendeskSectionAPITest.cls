@isTest(IsParallel=true)
public class ZendeskSectionAPITest {
	private static ZendeskSectionAPI zendeskSectionAPI = new ZendeskSectionAPI(null, null);

	@isTest
	static void getSectionsOk() {
		GetSectionsResponse response = new GetSectionsResponse();
		ZendeskSection section = new ZendeskSection();
		section.category_id = 1111;
		section.id = 2222;
		section.name = 'Section';
		response.sections = new List<ZendeskSection>{ section };

		HttpMockFactory mock = new HttpMockFactory(200, 'OK', JSON.serialize(response), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		List<ZendeskSection> sections = null;
		Test.startTest();
		sections = zendeskSectionAPI.getSections('en-us');
		Test.stopTest();

		system.assertEquals(response.sections.get(0).category_id, sections.get(0).category_id);
		system.assertEquals(response.sections.get(0).id, sections.get(0).id);
		system.assertEquals(response.sections.get(0).name, sections.get(0).name);
	}

	@isTest
	static void getSectionsFail() {
		GetSectionsResponse response = new GetSectionsResponse();
		ZendeskSection section = new ZendeskSection();
		section.category_id = 1111;
		section.id = 2222;
		section.name = 'Section';
		response.sections = new List<ZendeskSection>{ section };

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', JSON.serialize(response), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		List<ZendeskSection> sections = null;
		Test.startTest();
		sections = zendeskSectionAPI.getSections('en-us');
		Test.stopTest();

		system.assertEquals(null, sections);
	}

	@isTest
	static void createSectionOk() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';
		zendeskSectionAPI.setOAuthToken(token);

		CreateSectionResponse response = new CreateSectionResponse();
		response.section = new ZendeskSection();
		response.section.category_id = 1111;
		response.section.id = 2222;
		response.section.name = 'Section';

		HttpMockFactory mock = new HttpMockFactory(201, 'OK', JSON.serialize(response), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		ZendeskSection section = null;
		Test.startTest();
		section = zendeskSectionAPI.createSection('en-us', response.section);
		Test.stopTest();

		system.assertEquals(response.section.category_id, section.category_id);
		system.assertEquals(response.section.id, section.id);
		system.assertEquals(response.section.name, section.name);
	}

	@isTest
	static void createSectionFail() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';
		zendeskSectionAPI.setOAuthToken(token);

		CreateSectionResponse response = new CreateSectionResponse();
		response.section = new ZendeskSection();
		response.section.category_id = 1111;
		response.section.id = 2222;
		response.section.name = 'Section';

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', JSON.serialize(response), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		ZendeskSection section = null;
		Test.startTest();
		section = zendeskSectionAPI.createSection('en-us', response.section);
		Test.stopTest();

		system.assertEquals(null, section);
	}

	@isTest
	static void deleteSectionOk() {
		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskSectionAPI zendeskSectionAPI = new ZendeskSectionAPI(token, null);
		zendeskSectionAPI.metadataDAO = mockMetadataDAO;

		HttpMockFactory mock = new HttpMockFactory(204, 'OK', '', new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		Boolean response = zendeskSectionAPI.deleteSection('en-us', '1234');
		Test.stopTest();

		system.assertEquals(true, response, '');
	}

	@isTest
	static void deleteSectionFail() {
		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskSectionAPI zendeskSectionAPI = new ZendeskSectionAPI(token, null);
		zendeskSectionAPI.metadataDAO = mockMetadataDAO;

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', '', new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		Boolean response = zendeskSectionAPI.deleteSection('en-us', '1234');
		Test.stopTest();

		system.assertEquals(false, response, '');
	}

	@isTest
	static void updateSectionOk() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';
		zendeskSectionAPI.setOAuthToken(token);

		UpdateSectionResponse response = new UpdateSectionResponse();
		response.section = new ZendeskSection();
		response.section.category_id = 1111;
		response.section.id = 2222;
		response.section.name = 'Section';
		response.section.position = 12;

		HttpMockFactory mock = new HttpMockFactory(200, 'OK', JSON.serialize(response), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		ZendeskSection section = null;
		Test.startTest();
		section = zendeskSectionAPI.updateSection('en-us', response.section);
		Test.stopTest();

		system.assertEquals(response.section.category_id, section.category_id);
		system.assertEquals(response.section.id, section.id);
		system.assertEquals(response.section.name, section.name);
		system.assertEquals(response.section.position, section.position);
	}

	@isTest
	static void updateSectionFail() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';
		zendeskSectionAPI.setOAuthToken(token);

		UpdateSectionResponse response = new UpdateSectionResponse();
		response.section = new ZendeskSection();
		response.section.category_id = 1111;
		response.section.id = 2222;
		response.section.name = 'Section';
		response.section.position = 12;

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', JSON.serialize(response), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		ZendeskSection section = null;
		Test.startTest();
		section = zendeskSectionAPI.updateSection('en-us', response.section);
		Test.stopTest();

		system.assertEquals(null, section);
	}
}