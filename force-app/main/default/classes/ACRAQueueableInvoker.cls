public class ACRAQueueableInvoker {

    public class Request {
        @InvocableVariable(required=true)
        public Id contractId;

        @InvocableVariable(required=true)
        public String jsonResponse;
    }

    @InvocableMethod(label='Queue ACRA Contract Analysis')
    public static void enqueueAnalysis(List<Request> requests) {

        for (Request req : requests) {
            System.enqueueJob(
                new ACRAContractAnalysisQueueable(
                    req.contractId,
                    req.jsonResponse
                )
            );
        }
    }
}