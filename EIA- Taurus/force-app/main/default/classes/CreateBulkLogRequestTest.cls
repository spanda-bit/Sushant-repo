@isTest(IsParallel=true)
public class CreateBulkLogRequestTest {
	@isTest
	static void CreateBulkLogRequestTest() {
		CreateBulkLogRequest request = new CreateBulkLogRequest();
		request.logs = new List<Log>();
	}
}