enum LegalDocumentType {
  termsOfService,
  privacyPolicy,
  communityGuidelines,
}

class LegalSection {
  final String heading;
  final String body;

  const LegalSection({
    required this.heading,
    required this.body,
  });
}

class LegalDocumentContent {
  final String title;
  final String lastUpdated;
  final String summary;
  final List<LegalSection> sections;

  const LegalDocumentContent({
    required this.title,
    required this.lastUpdated,
    required this.summary,
    required this.sections,
  });

  static LegalDocumentContent forType(LegalDocumentType type) {
    switch (type) {
      case LegalDocumentType.termsOfService:
        return const LegalDocumentContent(
          title: 'Terms of Service',
          lastUpdated: 'Last updated: December 2026',
          summary:
              'These Terms of Service govern your use of Meetly, including profile discovery, group hangouts, messaging, and in-app credits.',
          sections: [
            LegalSection(
              heading: '1. Eligibility (18+ Only)',
              body:
                  'You must be at least 18 years old to create an account or use Meetly. By registering, you confirm that you meet the minimum age requirement and are legally able to enter into these terms. Only one account is permitted per verified phone number.',
            ),
            LegalSection(
              heading: '2. Account Verification & Security',
              body:
                  'Access to Meetly requires phone number verification via a one-time passcode (OTP). You are responsible for keeping your device and account secure and must never share OTP codes or transfer your account to another person.',
            ),
            LegalSection(
              heading: '3. User Content & Zero-Tolerance Policy',
              body:
                  'You retain ownership of the photos and bio you upload, and grant Meetly a limited license to display them within the app. In compliance with Google Play and Apple App Store standards, Meetly enforces zero tolerance for objectionable, abusive, harassing, fraudulent, sexually explicit, or illegal content. Violations may result in immediate content removal and permanent account termination.',
            ),
            LegalSection(
              heading: '4. Credits & Digital Purchases',
              body:
                  'Meetly offers optional in-app credits used for extra swipe packs, starting chats, or joining hangouts. Purchases are processed securely through Google Play Billing or Apple In-App Purchase, have no monetary value outside Meetly, and are non-refundable except as required by applicable law or store policy.',
            ),
            LegalSection(
              heading: '5. Safety, Blocking & Reporting',
              body:
                  'You can block or report any user or hangout directly inside the app. Our moderation team reviews reports promptly and may suspend or ban accounts that breach these Terms or our Community Guidelines.',
            ),
            LegalSection(
              heading: '6. Account Deletion & Termination',
              body:
                  'You may delete your account at any time from Profile settings or by contacting support. We reserve the right to suspend or terminate accounts that violate these Terms or pose a safety risk to the community.',
            ),
          ],
        );

      case LegalDocumentType.privacyPolicy:
        return const LegalDocumentContent(
          title: 'Privacy Policy',
          lastUpdated: 'Last updated: December 2026',
          summary:
              'Meetly respects your privacy. This policy explains what data we collect, why we use it, and how you control your information in line with Google Play Data Safety and Apple App Privacy standards.',
          sections: [
            LegalSection(
              heading: '1. Information We Collect',
              body:
                  '• Account Info: Phone number for OTP authentication, first name, date of birth (to verify 18+ eligibility), gender, and matching preferences.\n'
                  '• Profile & Media: Photos you select from your device gallery, bio, and interests.\n'
                  '• Location: Approximate city/area information used to show nearby profiles and local hangouts.\n'
                  '• Messages & Activity: Matches, hangout requests, and in-app chat messages.',
            ),
            LegalSection(
              heading: '2. How We Use Your Data',
              body:
                  'We use your information strictly to operate Meetly: verifying your identity, showing compatible profiles and nearby hangouts, delivering messages, processing in-app credit transactions, and enforcing safety and anti-spam protections.',
            ),
            LegalSection(
              heading: '3. Device Permissions',
              body:
                  '• Photo Library / Gallery: Requested only when you tap to upload or replace profile photos.\n'
                  '• Phone / SMS Autofill: Used optionally to help pre-fill your phone number and OTP.\n'
                  'You can revoke any permission at any time from your device Settings.',
            ),
            LegalSection(
              heading: '4. Data Sharing & Security',
              body:
                  'We do not sell your personal data to third parties or advertisers. Data is encrypted in transit and shared only with trusted infrastructure providers (such as authentication, cloud hosting, and store payment processors) under strict confidentiality obligations.',
            ),
            LegalSection(
              heading: '5. Data Retention & Deletion Rights',
              body:
                  'We retain your profile and messages while your account is active. You can edit your profile anytime or request permanent deletion of your account and personal data, which is processed within 30 days unless retention is required by law.',
            ),
            LegalSection(
              heading: '6. Children’s Privacy',
              body:
                  'Meetly is strictly for adults aged 18 and older. We do not knowingly collect data from anyone under 18, and any suspected underage account is immediately removed.',
            ),
          ],
        );

      case LegalDocumentType.communityGuidelines:
        return const LegalDocumentContent(
          title: 'Community Guidelines',
          lastUpdated: 'Last updated: December 2026',
          summary:
              'Meetly is built for genuine connections and safe real-world hangouts. Every member must follow these rules to keep the community welcoming and safe.',
          sections: [
            LegalSection(
              heading: '1. Treat Everyone with Respect',
              body:
                  'Harassment, hate speech, discrimination, bullying, threats, or unwanted sexual remarks are strictly prohibited in profiles, hangouts, and chats.',
            ),
            LegalSection(
              heading: '2. Be Authentic & 18+',
              body:
                  'Use real, recent photos of yourself and accurate age information. Impersonation, catfishing, fake accounts, or underage profiles will be permanently banned.',
            ),
            LegalSection(
              heading: '3. Zero Tolerance for Scams & Solicitation',
              body:
                  'Never ask other members for money, financial help, gift cards, or OTPs. Commercial promotion, spam, escorting, or solicitation of any kind is forbidden.',
            ),
            LegalSection(
              heading: '4. Safe In-Person Hangouts',
              body:
                  'When meeting someone or joining a group hangout: choose public venues, arrange your own transportation, tell a friend where you are going, and trust your instincts. Leave immediately if you feel uncomfortable.',
            ),
            LegalSection(
              heading: '5. Report & Block',
              body:
                  'If someone violates these guidelines or makes you feel unsafe, use the Report or Block option available on every profile, hangout, and chat screen. Our safety team reviews reports within 24 hours.',
            ),
          ],
        );
    }
  }
}
