@isTest(IsParallel=true)
public class CreateLogAttributesTest {
	@isTest
	static void createLogAttributesTest() {
		CreateLogAttrs attrs = new CreateLogAttrs();
		attrs.className = 'class';
		attrs.message = 'msg';
		attrs.methodName = 'method';
	}
}