public class ContractNotificationService {

    public static void sendNotification(
        List<String> emailAddresses,
        String subject,
        String messageBody
    ) {
        if (emailAddresses == null || emailAddresses.isEmpty()) {
            return;
        }

        if (String.isBlank(subject) || String.isBlank(messageBody)) {
            throw new IllegalArgumentException(
                'Subject and message are required.'
            );
        }

        Messaging.SingleEmailMessage email =
            new Messaging.SingleEmailMessage();

        email.setToAddresses(emailAddresses);
        email.setSubject(subject);
        email.setPlainTextBody(messageBody);

        Messaging.sendEmail(
            new Messaging.SingleEmailMessage[]{ email }
        );
    }
}