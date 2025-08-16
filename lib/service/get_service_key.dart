import 'package:googleapis_auth/auth_io.dart';

class GetServiceKey {
  Future<String> getServerKeyToken() async {
    final scopes = [
      'https://www.googleapis.com/auth/userinfo.email',
      'https://www.googleapis.com/auth/firebase.database',
      'https://www.googleapis.com/auth/firebase.messaging',
    ];

    final client = await clientViaServiceAccount(
      ServiceAccountCredentials.fromJson({
        "type": "service_account",
        "project_id": "fir-notificationprime",
        "private_key_id": "92fc425eabade534d48b6b6d155bebf5aebd813a",
        "private_key":
            "-----BEGIN PRIVATE KEY-----\nMIIEvgIBADANBgkqhkiG9w0BAQEFAASCBKgwggSkAgEAAoIBAQC8VPrfF2R7enlT\nHIzPjKPkMaJGN2HJrny9NRdYdzUfGYg8dtI+xrEgncz4CYx7krab55uB6izwCKq5\ndaBnACmct29gmmi6AurJcKMD2GfUMpTRL/aVijAeXUw9iDCyBGkpWJRMvpehrYR/\nACWVdfFda9uPAR/h08GNp+Ww5ECfIvr7satS2i3Q2anObtsPbfAdBsoj8V/wtPkT\nTVGZuKmf9xRwNRD1mkd+QGA04uKGpcIPV2gVMAtIS7AXT9VjXbiqG24WBNabRK/q\ntKm7yUGhVQt27A1qH+ABoslcl7sTQE2HAEvt5JnKnswASHbOJkVWUYfPPWWTBbp3\nAMok4K9TAgMBAAECggEACr4FfJckKJ+Q7wrYWfhUMC5ylUhlwAVqC7giXO3ubkKH\nEP0tZd5FzoNMZIjVkLDgJfQShy5ZIiyPDGVnYP394aNcQNQzOApK48g/IXeFCJyv\n/LScfzrIHttEf4KsAGNxr3rkI/J/yf2QlVaSo5FRffoqe7WH4NoywUaROpidD6vr\n5sPuvRGo9WON+UmLulnijlR8rGpKsO+Dn8nzxfZBk2CK7w5uP862nAi73Mm9SD0j\nDnRyYF12OHIa1IIRjS8dID3Sodxiaehewvt0pWZ3HOk9Me8YLM3Us5g2ez4k7fJL\nxLmwF7ChllsFcwZF6Hk05KG9y5ZH7qB52WLs9V4NwQKBgQDeyD92MNdgzZTwwZJd\nYrbs26w8YZjXfYXSgmFZUqGqj14NyDpp9f1OvkzTItYcEH3m7JJH7WGh4Q/f/O0f\nmXnVjGIsVxsjL4ib/KbgciY6FDnQ3zlBqISkiadVSMxERm7YnrEXsbI5csGrKTGh\nZA2HmmzDJjuAfSXpTz5jMYLCkwKBgQDYab3S3Cdv7g+LQew06EmD38BdU2If7f50\njwKq6NI/nLSUl2GeOlEfDImJEBF+6PMjZtSLuHbiiGQqI4YIHzJtVe2+/+P2uCoy\nrWcUOqSUs+Cz/T/9DzVXSglCSC/ZFuau2pTi5bu+xTwXzwnlIDIlXvEfd/rc1u75\n5ouDLgKYQQKBgQCbdVjzfLmOj2azaiBckhnbxp61s9UX6juL3fdYgVTW1BxpuaMp\ndcJBRIIPg2utQcTZc5PQJVHPyGFvh+tf9ZUS81c+YbpKH01QrEk2rfEG7j46BsrJ\ninKk7nmaBaakrhGDj5k8U39unymN6rz7Rfo6+gOTWgaDbtEZsXZzeYUpiQKBgC3B\nLYEHSs8/ZcnrhiUpd2GKTQFuP7DAgKvkEIxR7SHF3+gKmXj6m2wVGn8ABrLuTXmO\npCFmPrxmWccO+6d78Q1svXdEYs4m4cUVJFYCkAlgfoGPaZf3Py/VV1/MI1GipeMS\nE6hlKeyLhskB3PW0eOWtzQz6MO/AAYaUV6rEb4gBAoGBAJ/wfZrrUl+yIFtFk8qa\nqkaukPLSpv3ymDHkJhaayzAcZUmyT6BrEszge/zocJ6yzUkYRoMUKDaRjpSUHePk\nXKQa7wNUZG2+HnK64Fx9yJkhrA+tS/f3EBf1PIQoSC5rfTBJwiXfeno2aikhW9lC\nYrS769m/P9nAa81yyB7ZO8Gw\n-----END PRIVATE KEY-----\n",
        "client_email":
            "firebase-adminsdk-fbsvc@fir-notificationprime.iam.gserviceaccount.com",
        "client_id": "103877090213920482328",
        "auth_uri": "https://accounts.google.com/o/oauth2/auth",
        "token_uri": "https://oauth2.googleapis.com/token",
        "auth_provider_x509_cert_url":
            "https://www.googleapis.com/oauth2/v1/certs",
        "client_x509_cert_url":
            "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-fbsvc%40fir-notificationprime.iam.gserviceaccount.com",
        "universe_domain": "googleapis.com",
      }),
      scopes,
    );
    final accessServerKey = client.credentials.accessToken.data;
    return accessServerKey;
  }
}
