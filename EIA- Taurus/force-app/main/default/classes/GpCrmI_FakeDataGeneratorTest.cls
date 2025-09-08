@isTest(IsParallel=true)
public class GpCrmI_FakeDataGeneratorTest {
	@isTest
	static void getRandomString() {
		String random = GpCrmI_FakeDataGenerator.getRandomString(3);
		System.assert(random.length() == 3);
	}

	@isTest
	static void getRandomCompany() {
		String random = GpCrmI_FakeDataGenerator.getRandomCompany();
		System.assert(random.length() > 0);
	}
}