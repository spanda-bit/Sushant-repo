/*  
    String jobName = 'UpdateBillableUntil10thforAdvisoryServices';
    String cronExpression = '0 0 0 1,11 * ? *'; // This expression triggers at midnight on the 1st and 11th day of every month
    System.schedule(jobName, cronExpression, new AdvisorySchedulerBillableUntil10th());
    In the cronExpression, the values '0 0 0 1,11 * ? *' break down as follows:
    0 0 0: Represents midnight (hour, minute, second).
    1,11 in the fourth field represents the days of the month (1 and 11).
    *: Indicates every month.
    ?: Specifies no specific day of the week.
    *: Specifies no specific year.
 */global class  AdvisorySchedulerBillableUntil10th implements Schedulable {
    global void execute(SchedulableContext sc) {
        // Instantiate the batch class and execute it
        AdvisoryBatchBillableUntil10th batch = new AdvisoryBatchBillableUntil10th();
        Database.executeBatch(batch);
    }
}