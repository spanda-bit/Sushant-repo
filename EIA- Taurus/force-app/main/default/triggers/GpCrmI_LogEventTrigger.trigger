/**
 * @description       :
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 01-03-2025
 * @last modified by  : Maciej Konczal
 **/
trigger GpCrmI_LogEventTrigger on GpCrmI_Log_Event__e (after insert) {
	GpCrmI_Logger.insertLogEvents((List<GpCrmI_Log_Event__e>) Trigger.new); 
}