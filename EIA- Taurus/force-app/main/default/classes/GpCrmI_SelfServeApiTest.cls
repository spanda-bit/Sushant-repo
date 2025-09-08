@IsTest(IsParallel=false)
public class GpCrmI_SelfServeApiTest {
	@TestSetUp
	static void setUp() {
		Country__c country = TestDataFactory.createCountry(true);
		Product2 contractorProduct = TestDataFactory.createProduct('GP Contractor', 'GP_CONTRACTOR', 'USD', true);
		PricebookEntry standardPricebookEntry = TestDataFactory.createPricebookEntryStandard(contractorProduct.Id, true);
		Pricebook2 testPricebook = TestDataFactory.createPriceBook('Universal Price Book', true, true);
		PricebookEntry contractorPricebookEntry = TestDataFactory.createPricebookEntry(
			testPricebook.id,
			contractorProduct.Id,
			true
		);
		//Account partner = TestDataFactory.createPartnerAccount('partner account');
	}

	@IsTest
	static void shouldSubmitSuccess() {
		// given
		GpCrmI_SelfServePayload payload = GpCrmI_TestUtils.generatePayload('USD');
		payload.partnerName = null;
		RestRequest req = new RestRequest();
		RestResponse res = new RestResponse();
		req.requestBody = Blob.valueOf(JSON.serialize(payload));
		req.requestURI = '/services/apexrest/selfserve';
		req.httpMethod = 'PUT';
		RestContext.request = req;
		RestContext.response = res;

		// when
		GpCrmI_SelfServeApi.doPut();

		// then
		GpCrmI_SelfServeResult responseBody = (GpCrmI_SelfServeResult) JSON.deserialize(
			res.responseBody.toString(),
			GpCrmI_SelfServeResult.class
		);
		System.assertEquals(200, res.statusCode, responseBody.message);
		System.assert(responseBody.accountId != null);
		System.assert(responseBody.contactId != null);
		System.assert(responseBody.opportunityId != null);
		System.assert(responseBody.opportunityStageName != null);
		System.assertEquals('Discovery & Value Setting', responseBody.opportunityStageName);

		// do the second request to create the quote and quote line
		// given
		payload = GpCrmI_TestUtils.generatePayload('USD');
		payload.accountId = responseBody.accountId;
		payload.contactId = responseBody.contactId;
		payload.opportunityId = responseBody.opportunityId;
		req.requestBody = Blob.valueOf(JSON.serialize(payload));

		// when
		GpCrmI_SelfServeApi.doPut();

		// then
		responseBody = (GpCrmI_SelfServeResult) JSON.deserialize(res.responseBody.toString(), GpCrmI_SelfServeResult.class);
		System.assertEquals(200, res.statusCode);
		System.assert(responseBody.accountId != null);
		System.assert(responseBody.contactId != null);
		System.assert(responseBody.opportunityId != null);
		System.assert(responseBody.opportunityStageName != null);
		System.assertEquals(
			'Proposal',
			responseBody.opportunityStageName,
			'The opportunity should be Negotiations L1'
		);
	}

	@IsTest
	static void shouldSubmitErrorEmptyPayload() {
		// given
		GpCrmI_SelfServePayload payload = new GpCrmI_SelfServePayload(); // empty payload
		RestRequest req = new RestRequest();
		RestResponse res = new RestResponse();

		req.requestBody = Blob.valueOf(JSON.serialize(payload));

		req.requestURI = '/services/apexrest/selfserve';
		req.httpMethod = 'PUT';
		RestContext.request = req;
		RestContext.response = res;

		// when
		GpCrmI_SelfServeApi.doPut();

		// then
		GpCrmI_SelfServeResult responseBody = (GpCrmI_SelfServeResult) JSON.deserialize(
			res.responseBody.toString(),
			GpCrmI_SelfServeResult.class
		);
		System.assertEquals(400, res.statusCode);
	}

	@IsTest
	static void shouldSubmitErrorUnsupportedPartner() {
		// given
		GpCrmI_SelfServePayload payload = GpCrmI_TestUtils.generatePayload('USD');
		payload.partnerName = 'bad';
		RestRequest req = new RestRequest();
		RestResponse res = new RestResponse();

		req.requestBody = Blob.valueOf(JSON.serialize(payload));

		req.requestURI = '/services/apexrest/selfserve';
		req.httpMethod = 'PUT';
		RestContext.request = req;
		RestContext.response = res;

		// when
		GpCrmI_SelfServeApi.doPut();

		// then
		GpCrmI_SelfServeResult responseBody = (GpCrmI_SelfServeResult) JSON.deserialize(
			res.responseBody.toString(),
			GpCrmI_SelfServeResult.class
		);
		System.assertEquals(400, res.statusCode);
	}
}