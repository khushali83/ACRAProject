public class ACRAContractAnalysisQueueable
    implements Queueable {

    private Id contractId;
    private String jsonResponse;

    public ACRAContractAnalysisQueueable(
        Id contractId,
        String jsonResponse
    ) {
        this.contractId = contractId;
        this.jsonResponse = jsonResponse;
    }

    public void execute(QueueableContext context) {

        if (contractId == null) {
            throw new IllegalArgumentException(
                'Contract ID is required.'
            );
        }

        if (String.isBlank(jsonResponse)) {
            throw new IllegalArgumentException(
                'Analysis response is required.'
            );
        }

        ContractAnalysisService.processContractAnalysis(
            contractId,
            jsonResponse
        );
    }
}