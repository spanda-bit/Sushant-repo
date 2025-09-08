@isTest(IsParallel=true)
public class ZendeskAttachmentTest {
	@isTest
	static void ZendeskAttachmentTest() {
		ZendeskAttachment attch = new ZendeskAttachment();
		attch.id = 1;
		attch.article_id = 1;
		attch.content_type = 'type';
		attch.content_url = 'url';
		attch.file_name = 'file';
		attch.inline = false;
		attch.size = 1;
	}
}