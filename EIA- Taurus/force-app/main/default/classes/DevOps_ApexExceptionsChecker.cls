// this class is executed daily at midnight to look for logs with apex exception
// if there are errors, it sends an email to stakeholders with a csv file attached
// that contains all the errors found the generated the previous day
// it can be executed at any time: DevOps_ApexExceptionsChecker.process();
global class DevOps_ApexExceptionsChecker implements Schedulable {
	public static final String JOB_NAME = 'GP Apex Exceptions Checker';
	private static final String PROCESS_NAME = 'DevOps_ApexExceptionsChecker';
	public static String[] EMAIL_RECIPIENTS_PROD = new List<String>{ 'c-acanavesi@g-p.com' };

	public static String[] EMAIL_RECIPIENTS_LOWER_ENVS = new List<String>{ 'c-acanavesi@g-p.com' };

	global void execute(SchedulableContext sc) {
		if (!Test.isRunningTest())
			DevOps_ApexExceptionsChecker.process();
	}

	// DevOps_ApexExceptionsChecker.schedule(null);
	global static void schedule(String jobName) {
		DevOps_ApexExceptionsChecker m = new DevOps_ApexExceptionsChecker();
		String sch = '0 0 0 * * ?'; // Runs at midnight (00:00:00) every day.
		if (jobName != null) {
			System.schedule(jobName, sch, m);
		} else {
			System.schedule(JOB_NAME, sch, m);
		}
	}

	// DevOps_ApexExceptionsChecker.process();
	@future(callout=true)
	public static void process() {
		// running today to get results from yesterday
		List<EventLogFile> results = [
			SELECT Id, CreatedDate, EventType, LogDate, LogFileLength, LogFile
			FROM EventLogFile
			WHERE EventType = 'ApexUnexpectedException' AND LogDate = LAST_N_DAYS:2
			ORDER BY CreatedDate DESC
			LIMIT 1
		];

		// manually download the csv from https://globalizationpartners--gpint.sandbox.my.salesforce-setup.com/lightning/setup/ElfBrowser/home
		if (results.size() > 0) {
			EventLogFile log = results.get(0);
			Integer fourMB = 4 * 1024 * 1024;
			if (log.LogFileLength < fourMB && log.LogFile != null) {
				processLogFile(log.LogFile);
			} else {
				Decimal mb = Math.round((log.LogFileLength / 1024) / 1024);
				System.debug('log file to large,  size: ' + mb + 'MB');
			}
		}
	}

	public static void processLogFile(Blob logFile) {
		String logContent = logFile.toString();

		// create a file to be attached by email
		ContentVersion cv = new ContentVersion();
		cv.Title = 'DevOps_ApexExceptionsChecker_ApexUnexpectedException_' + DateTime.now().getTime();
		cv.PathOnClient = cv.Title + '.csv';
		cv.VersionData = logFile;
		insert cv;
		sendEmail(cv.id);
		GpCrmI_Logger.warning('Unexpected Apex Exceptions found', 'DevOps_ApexExceptionsChecker', PROCESS_NAME);
	}

	public static void sendEmail(String contentVersionId) {
		Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
		System.Domain domain = System.DomainParser.parse(URL.getOrgDomainUrl());
		String envName = 'Prod';
		if (domain.getSandboxName() != null) {
			// for prod this is null
			envName = domain.getSandboxName();
		}

		if (envName == 'Prod') {
			email.setToAddresses(EMAIL_RECIPIENTS_PROD);
		} else {
			email.setToAddresses(EMAIL_RECIPIENTS_LOWER_ENVS);
		}

		String subject = '[' + envName + '] Salesforce Apex Unexpected Exception ' + Date.today();
		email.setSubject(subject);

		String body = 'This is an automated alert to inform you that there are unexpected Apex errors. </br>';
		body += 'Please see the CSV attachment for the day ' + Date.today();

		body += '<p><em>This email was sent from the Apex class DevOps_ApexExceptionsChecker</em></p>';

		email.setHtmlBody(body);
		List<String> ids = new List<String>{ contentVersionId };
		email.setEntityAttachments(ids);

		OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = 'noreply@g-p.com'];
		if (owea.size() > 0) {
			email.setOrgWideEmailAddressId(owea.get(0).Id);
		}

		// Send the email
		Messaging.SendEmailResult[] results = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
		for (Messaging.SendEmailResult res : results) {
			if (res.isSuccess()) {
				System.debug('email sent');
			} else {
				String message = 'error sending email with unhandled apex errors ' + res.getErrors();
				GpCrmI_Logger.error(message, '', PROCESS_NAME);
			}
		}
	}
}