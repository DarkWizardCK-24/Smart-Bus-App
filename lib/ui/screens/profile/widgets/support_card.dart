import 'package:material_ui/material_ui.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportCard extends StatelessWidget {
  const SupportCard({super.key, this.phone, this.email});
  final String? phone;
  final String? email;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: EdgeInsets.zero,
        child: Column(children: [
          if (phone != null)
            ListTile(
              leading: const Icon(Icons.call_outlined),
              title: Text(phone!),
              subtitle: const Text('Call support'),
              onTap: () => launchUrl(Uri(scheme: 'tel', path: phone)),
            ),
          if (email != null)
            ListTile(
              leading: const Icon(Icons.mail_outline_rounded),
              title: Text(email!),
              subtitle: const Text('Email support'),
              onTap: () => launchUrl(Uri(scheme: 'mailto', path: email)),
            ),
          if (phone == null && email == null)
            const ListTile(
              leading: Icon(Icons.support_agent_rounded),
              title: Text('Contact your bus operator'),
              subtitle: Text('Operator support numbers are printed on each ticket.'),
            ),
        ]),
      );
}
