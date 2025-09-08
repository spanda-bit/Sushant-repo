// Execute it as: DevOps_LimitsChecker.process();
// To add a new alarm:
//   Step 1: execute the /services/data/v61.0/limits and see the name of limit, i.e: DailyDeliveredPlatformEvents
//   Step 2: create new entry for the custom object "DevOps_LimitsCheckerSetting__c"
global class DevOps_LimitsChecker implements Schedulable {
	private static final String PROCESS_NAME = 'DevOps_LimitsChecker';
	public static final String JOB_NAME = 'GP Limits Checker';
	public static String[] EMAIL_RECIPIENTS_PROD = new List<String>{
		'sgibson@g-p.com',
		'c-acanavesi@g-p.com',
		'salesforce.service@globalization-partners.com',
		'abhadarge@g-p.com',
		'spanda@g-p.com',
		'rkatthi@g-p.com',
		'starforce@g-p.com'
	};

	public static String[] EMAIL_RECIPIENTS_LOWER_ENVS = new List<String>{
		'c-acanavesi@g-p.com',
		'abhadarge@g-p.com',
		'spanda@g-p.com'
	};

	global void execute(SchedulableContext sc) {
		if (!Test.isRunningTest())
			DevOps_LimitsChecker.process();
	}

	// DevOps_LimitsChecker.schedule();
	global static void schedule(String jobName) {
		DevOps_LimitsChecker m = new DevOps_LimitsChecker();
		// every hours is the minimum. If we want every 15 minutes, we have to schedules 4 jobs with hour 00, 00:15,, etc
		String sch = '0 0 * * * ?'; // every hour
		if (jobName != null) {
			System.schedule(jobName, sch, m);
		} else {
			System.schedule(JOB_NAME, sch, m);
		}
	}

	public class DevOps_AlertLimit {
		public String name;
		public Integer currentRemainigPercentage;
		public Double maxValue;
		public Double remainingValue;
		public Integer threashold; // percentage
		public Boolean enableNotificacion;
		public Id settingId;
		public DateTime lastNotification;
		public Integer hoursSinceLastNotification;
		// example: quantity of platform events emitted in the las two days
		// this variable could have html text in order to be sent by email
		public String extendedInfo;

		// conditions to meet for sending the notification
		public Boolean isSendNotification() {
			return enableNotificacion && hoursSinceLastNotification > 24 && currentRemainigPercentage < threashold;
		}

		public override String toString() {
			String message = 'Alarm name: ' + name;
			message += ' Remaining percentage: ' + currentRemainigPercentage + '%';
			message += ' Threashold: ' + threashold + '%';
			message += ' Max value: ' + maxValue;
			message += ' Remaining value: ' + remainingValue;
			message += ' Last Notification sent: ' + lastNotification;
			message += ' To be sent: ' + isSendNotification();
			if (extendedInfo != null)
				message += ' Extended Info: ' + extendedInfo;
			return message;
		}
	}

	// DevOps_LimitsChecker.process();
	@future(callout=true)
	public static void process() {
		List<DevOps_AlertLimit> alarms = getAlerts();
		List<DevOps_LimitsCheckerSetting__c> settingsToUpdate = new List<DevOps_LimitsCheckerSetting__c>();
		for (DevOps_AlertLimit alarm : alarms) {
			DevOps_LimitsCheckerSetting__c setting = new DevOps_LimitsCheckerSetting__c();
			setting.Id = alarm.settingId;
			setting.Remaining_Percentage__c = alarm.currentRemainigPercentage;
			setting.Max_Value__c = alarm.maxValue;
			setting.Remaining_Value__c = alarm.remainingValue;
			setting.Remaining_Percentage_Last_Update__c = DateTime.now();
			settingsToUpdate.add(setting);
			Boolean send = alarm.isSendNotification();
			if (send) {
				setExtendedInfo(alarm);
				String message = alarm.toString();
				GpCrmI_Logger.warning(message, alarm.settingId, 'DevOps_LimitsCheckerSetting__c', PROCESS_NAME);
				setting.Last_Notification__c = DateTime.now();
				sendEmail(alarm);
			}
		}
		update settingsToUpdate;
	}

	private static void setExtendedInfo(DevOps_AlertLimit alert) {
		String extendedInfo = null;
		if (alert.Name == 'DailyDeliveredPlatformEvents') {
			extendedInfo = getExtendedInfoPlatformEvents();
		} else if (alert.Name == 'DataStorageMB') {
			// TODO
			// Add a link to https://globalizationpartners.lightning.force.com/lightning/setup/CompanyResourceDisk/home
		}
		alert.extendedInfo = extendedInfo;
	}

	// DevOps_LimitsChecker.getExtendedInfoPlatformEvents();
	public static String getExtendedInfoPlatformEvents() {
		// DailyDeliveredPlatformEvents limit is consumed for events that were delivered to the rest of the world such as AWS through event relay
		// filter by date thus:
		// AND StartDate >= 2024-12-16T00:00:00.000+0000
		// AND EndDate <= 2024-12-21T00:00:00.000+0000
		List<PlatformEventUsageMetric> events = [
			SELECT Id, ExternalId, Name, StartDate, EndDate, Value, EventName, UsageType, EventType, Client, TimeSegment
			FROM PlatformEventUsageMetric
			WHERE TimeSegment = 'daily' AND UsageType = 'DELIVERY'
			ORDER BY Value DESC
			LIMIT 5
		];

		String extendedInfo = '';
		if (events.size() > 0) {
			extendedInfo = 'The most events triggered: </br><ul>';
			for (PlatformEventUsageMetric metric : events) {
				extendedInfo +=
					'<li>Event Name: ' +
					metric.EventName +
					'</li><li>Events: ' +
					metric.Value +
					'</li>' +
					'<li>Start Date: ' +
					metric.StartDate +
					'</li><li>End Date: ' +
					metric.EndDate +
					'</li><li>Client: ' +
					metric.Client +
					'</li>' +
					'<li>Event Type: ' +
					friendlyEventType(metric.EventType) +
					'</li>';
			}
			extendedInfo = '</ul>';
		}

		// count last modifications on related objects in order to have more insights
		// remember that every modification could deliver a new platform event
		extendedInfo += '</br>';
		extendedInfo += countModifications('Account');
		extendedInfo += '</br>';
		extendedInfo += countModifications('Contact');
		extendedInfo += '</br>';
		extendedInfo += countModifications('Opportunity');
		extendedInfo += '</br>';
		System.debug(extendedInfo);
		return extendedInfo;
	}

	private static String friendlyEventType(String eventType) {
		if (eventType == 'CHANGE_EVENT') {
			return 'Change Data Capure';
		} else if (eventType == 'CUSTOM_PLATFORM_EVENT') {
			return 'Platform Event Custom';
		}
		return eventType;
	}

	private static String countModifications(String objectName) {
		String query = 'SELECT DAY_ONLY(LastModifiedDate) day, LastModifiedBy.Name user, Count(Id) qty';
		query += ' FROM ' + objectName + ' WHERE LastModifiedDate = LAST_N_DAYS:3';
		query += ' GROUP BY DAY_ONLY(LastModifiedDate), LastModifiedBy.Name';
		query += ' ORDER BY Count(Id) DESC';
		query += ' LIMIT 5';
		List<sObject> results = Database.query(query);

		String result = 'Last modifications on ' + objectName;
		result += '<ul>';
		for (sObject item : results) {
			AggregateResult ar = (AggregateResult) item;
			DateTime day = (DateTime) ar.get('day');
			String user = (String) ar.get('user');
			Integer qty = (Integer) ar.get('qty');
			result += '<li>' + qty + ' modifications by ' + user + ' on ' + day + '</li>';
		}
		result += '</ul>';
		return result;
	}

	private static Map<String, DevOps_LimitsCheckerSetting__c> getSettings() {
		List<DevOps_LimitsCheckerSetting__c> settings = [
			SELECT Id, Name, Enable_Notification__c, Threshold__c, Last_Notification__c
			FROM DevOps_LimitsCheckerSetting__c
		];
		Map<String, DevOps_LimitsCheckerSetting__c> settingsMap = new Map<String, DevOps_LimitsCheckerSetting__c>();
		for (DevOps_LimitsCheckerSetting__c setting : settings) {
			settingsMap.put(setting.Name, setting);
		}
		return settingsMap;
	}

	public static List<DevOps_AlertLimit> getAlerts() {
		Map<String, DevOps_LimitsCheckerSetting__c> settingsMap = getSettings();
		List<DevOps_AlertLimit> alarms = new List<DevOps_AlertLimit>();
		Map<String, DevOps_AlertLimit> remainingMap = getLimits();
		for (String key : remainingMap.keySet()) {
			DevOps_LimitsCheckerSetting__c setting = settingsMap.get(key);
			if (setting != null) {
				DevOps_AlertLimit limitValues = remainingMap.get(key);
				//System.debug('limit name: '+setting.Name+' current value: '+currentPercentage+' threshold: '+setting.Threshold__c);
				Long timeDifferenceMillis = DateTime.now().getTime() - setting.Last_Notification__c.getTime();
				// Convert milliseconds to hours
				Integer timeDifferenceHours = Math.round(timeDifferenceMillis / (1000 * 60 * 60));
				DevOps_AlertLimit alert = new DevOps_AlertLimit();
				alert.name = setting.Name;
				alert.currentRemainigPercentage = limitValues.currentRemainigPercentage;
				alert.maxValue = limitValues.maxValue;
				alert.remainingValue = limitValues.remainingValue;
				alert.threashold = Integer.valueOf(setting.Threshold__c);
				alert.enableNotificacion = setting.Enable_Notification__c;
				alert.settingId = setting.Id;
				alert.lastNotification = setting.Last_Notification__c;
				alert.hoursSinceLastNotification = timeDifferenceHours;
				alarms.add(alert);
			}
		}
		return alarms;
	}

	public static Map<String, DevOps_AlertLimit> getLimits() {
		HttpRequest req = new HttpRequest();
		req.setEndpoint(System.Url.getOrgDomainUrl().toExternalForm() + '/services/data/v61.0/limits');
		req.setMethod('GET');
		req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());

		Http http = new Http();
		HttpResponse res = http.send(req);

		if (res.getStatusCode() != 200)
			throw new GpCrmI_Exception(
				'error getting limits from API. Status code: ' +
					res.getStatusCode() +
					' Status message: ' +
					res.getStatus()
			);

		// key: the name of the limit, i.e: DataStorageMBMax
		// value: the remaining percentage, i.e: 98
		Map<String, DevOps_AlertLimit> remainingMap = new Map<String, DevOps_AlertLimit>();

		// Example response:
		//{
		//  "DailyDeliveredPlatformEvents" : {
		//    "Max" : 50000,
		//    "Remaining" : 49974
		//  },
		//  "DataStorageMB " : {
		//    "Max" : 3000,
		//    "Remaining" : 2987
		//  }
		//}

		String responseBody = res.getBody();
		System.debug('response');
		System.debug(responseBody);
		Map<String, Object> limitsMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);

		// Iterate through the JSON nodes dynamically
		for (String key : limitsMap.keySet()) {
			// Each limit will be a Map<String, Object>
			Map<String, Object> limitData = (Map<String, Object>) limitsMap.get(key);
			Double maxLimit = (Double) limitData.get('Max');
			Double remainingLimit = (Double) limitData.get('Remaining');
			DevOps_AlertLimit limitValues = new DevOps_AlertLimit();
			limitValues.currentRemainigPercentage = 0;
			limitValues.maxValue = maxLimit;
			limitValues.remainingValue = remainingLimit;
			if (maxLimit > 0) {
				limitValues.currentRemainigPercentage = Math.round((remainingLimit * 100) / maxLimit);
			}

			remainingMap.put(key, limitValues);

			// PermissionSets is a special now that has an extra level:
			// "PermissionSets" : {
			// 		"Max" : 1500,
			// 		"Remaining" : 1253,
			// 		"CreateCustom" : {
			//   		"Max" : 1000,
			//   		"Remaining" : 813
			// 		}
			//  },
			if (key == 'PermissionSets') {
				Map<String, Object> customNode = (Map<String, Object>) limitData.get('CreateCustom');
				maxLimit = (Double) customNode.get('Max');
				remainingLimit = (Double) customNode.get('Remaining');
				Integer remainingPercentage = 0;
				if (maxLimit > 0) {
					remainingPercentage = Math.round((remainingLimit * 100) / maxLimit);
				}

				DevOps_AlertLimit limitValuesPs = new DevOps_AlertLimit();
				limitValuesPs.currentRemainigPercentage = remainingPercentage;
				limitValuesPs.maxValue = maxLimit;
				limitValuesPs.remainingValue = remainingLimit;

				remainingMap.put('PermissionSetsCustom', limitValuesPs);
			}
		}
		return remainingMap;
	}

	/*
// Send a test email this:
DevOps_AlertLimit alert = new DevOps_AlertLimit();
alert.name = 'abc';
alert.currentRemainigPercentage = 4;
alert.threashold = 20;
alert.maxValue = 1000;
alert.remainingValue = 200;
alert.lastNotification = Date.today();
alert.extendedInfo = 'test extended info'
DevOps_LimitsChecker.sendEmail(alert);
*/
	public static void sendEmail(DevOps_AlertLimit alert) {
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

		String subject =
			'[' +
			envName +
			'] Salesforce Limit Nearing Threshold: ' +
			alert.name +
			' at ' +
			alert.currentRemainigPercentage +
			'%';
		email.setSubject(subject);

		String body = 'This is an automated alert to inform you that a Salesforce limit is approaching its threshold.</br> ';
		body += 'Please review the details and take the necessary action to prevent potential service interruptions.</br></br>';
		body += 'Alarm name: ' + alert.name + '</br>';
		body += ' Current remaining percentage: ' + alert.currentRemainigPercentage + '%</br>';
		body += ' Threashold: ' + alert.threashold + '%</br>';
		body += ' Max value: ' + alert.maxValue + '</br>';
		body += ' Remaining value: ' + alert.remainingValue + '</br>';
		body += ' Last Notification: ' + alert.lastNotification + '</br></br>';
		if (alert.extendedInfo != null)
			body += ' </br>' + alert.extendedInfo + '</br>';

		body += '<p><em>This email was sent from the Apex class DevOps_LimitsChecker</em></p>';

		//email.setPlainTextBody(body);
		email.setHtmlBody(body);

		OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = 'noreply@g-p.com'];
		if (owea.size() > 0) {
			email.setOrgWideEmailAddressId(owea.get(0).Id);
		}

		// Send the email
		Messaging.SendEmailResult[] results = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
		for (Messaging.SendEmailResult res : results) {
			if (res.isSuccess()) {
				System.debug(
					'Limit nearing threshold alert email sent successfully for ' +
						alert.name +
						' at ' +
						alert.currentRemainigPercentage +
						'%'
				);
			} else {
				String message = 'error sending email with limit alert ' + alert.name + '. ' + res.getErrors();
				GpCrmI_Logger.error(message, 'DevOps_LimitsCheckerSetting__c', PROCESS_NAME, alert.settingId, true);
			}
		}
	}
}