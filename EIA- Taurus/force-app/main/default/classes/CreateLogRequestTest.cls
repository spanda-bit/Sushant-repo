@isTest(IsParallel=true)
public class CreateLogRequestTest {
	@isTest
	static void CreateLogRequestTest() {
		CreateLogRequest request = new CreateLogRequest();
		request.attributes = new CreateLogAttrs();
		request.logType = 'type';
	}
}