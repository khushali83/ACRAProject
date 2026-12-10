global class ACRAContractRiskScheduler
    implements Schedulable {

    global void execute(SchedulableContext context) {

        Database.executeBatch(
            new ACRAContractRiskBatch(),
            200
        );
    }
}