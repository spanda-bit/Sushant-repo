/**
 * Created by Andres Canavesi on 2024/03/14
 */

public with sharing class GpCrmI_Logger {
	public static void warning(String message, String objectName, String processName) {
		warning(message, null, objectName, processName);
	}

	public static void warning(String message, String objectId, String objectName, String processName) {
		log(message, 'WARNING', objectId, objectName, processName, true);
	}

	public static GpCrmI_Log__c info(String message, String objectName, String processName) {
		return info(message, null, objectName, processName);
	}

	public static GpCrmI_Log__c info(String message, String objectName, String processName, Boolean doInsert) {
		return info(message, null, objectName, processName, doInsert);
	}

	public static GpCrmI_Log__c info(String message, String objectId, String objectName, String processName) {
		return log(message, 'INFO', objectId, objectName, processName, true);
	}

	public static GpCrmI_Log__c info(
		String message,
		String objectId,
		String objectName,
		String processName,
		Boolean doInsert
	) {
		return log(message, 'INFO', objectId, objectName, processName, doInsert);
	}

	public static GpCrmI_Log__c error(
		String message,
		String objectName,
		String processName,
		String objectId,
		Boolean doInsert
	) {
		return log(message, 'ERROR', objectId, objectName, processName, doInsert);
	}

	public static GpCrmI_Log__c error(String message, String objectName, String processName, Boolean doInsert) {
		return log(message, 'ERROR', null, objectName, processName, doInsert);
	}

	public static GpCrmI_Log__c error(String message, String objectName, String processName) {
		return log(message, 'ERROR', null, objectName, processName, true);
	}

	public static void errorEvent(String message, String objectName, String objectId, String processName) {
		logEvent(message, objectName, objectId, processName, 'ERROR');
	}

	public static void infoEvent(String message, String objectName, String objectId, String processName) {
		logEvent(message, objectName, objectId, processName, 'INFO');
	}

	public static void warningEvent(String message, String objectName, String objectId, String processName) {
		logEvent(message, objectName, objectId, processName, 'WARNING');
	}

	public static void logEvent(String message, String objectName, String objectId, String processName, String level) {
		GpCrmI_Log_Event__e event = new GpCrmI_Log_Event__e(
			Log__c = message,
			Level__c = level,
			ObjectId__c = objectId,
			ObjectName__c = objectName,
			ProcessName__c = processName
		);
		List<GpCrmI_Log_Event__e> eventLogs = new List<GpCrmI_Log_Event__e>();
		eventLogs.add(event);
		EventBus.publish(eventLogs);
	}

	public static void insertLogEvents(List<GpCrmI_Log_Event__e> eventLogs) {
		List<GpCrmI_Log__c> logs = new List<GpCrmI_Log__c>();

		for (GpCrmI_Log_Event__e eventLog : eventLogs) {
			GpCrmI_Log__c log = log(
				eventLog.Log__c,
				eventLog.Level__c,
				eventLog.ObjectId__c,
				eventLog.ObjectName__c,
				eventLog.ProcessName__c,
				false
			);
			logs.add(log);
		}

		insert logs;
	}

	public static GpCrmI_Log__c log(
		String message,
		String level,
		String objectId,
		String objectName,
		String processName,
		Boolean doInsert
	) {
		GpCrmI_Log__c log = new GpCrmI_Log__c();
		log.ObjectId__c = objectId;
		log.ObjectName__c = objectName;
		log.ProcessName__c = processName;
		log.Summary__c = message != null ? message.abbreviate(250) : 'null';
		log.Log__c = message != null ? message : 'null';
		log.Level__c = level != null ? level : 'ERROR';
		if (objectId != null) {
			Id objId = Id.valueOf(objectId);
			if (objId.getSobjectType() == Schema.Account.SObjectType)
				log.Account__c = objId;
			else if (objId.getSobjectType() == Schema.Opportunity.SObjectType)
				log.Opportunity__c = objId;
		}
		if (doInsert)
			insert log;
		return log;
	}

	public static void saveLogs(List<Database.SaveResult> saveResults, String objectName, String processName) {
		List<GpCrmI_Log__c> logs = new List<GpCrmI_Log__c>();
		for (Database.SaveResult sr : saveResults) {
			if (!sr.isSuccess()) {
				GpCrmI_Log__c log = new GpCrmI_Log__c();
				log.ObjectId__c = sr.getId();
				log.ObjectName__c = objectName;
				log.ProcessName__c = processName;
				log.Log__c = JSON.serialize(sr.getErrors());
				log.Summary__c = log.Log__c != null ? log.Log__c.abbreviate(250) : 'null';
				log.Level__c = 'ERROR';
				logs.add(log);
			}
		}

		insert logs;
	}

	public static void saveLogs(List<Database.DeleteResult> deleteResults, String objectName, String processName) {
		List<GpCrmI_Log__c> logs = new List<GpCrmI_Log__c>();
		for (Database.DeleteResult sr : deleteResults) {
			if (!sr.isSuccess()) {
				GpCrmI_Log__c log = new GpCrmI_Log__c();
				log.ObjectId__c = sr.getId();
				log.ObjectName__c = objectName;
				log.ProcessName__c = processName;
				log.Summary__c = 'error';
				log.Log__c = JSON.serialize(sr.getErrors());
				log.Level__c = 'ERROR';
				logs.add(log);
			}
		}

		insert logs;
	}
}