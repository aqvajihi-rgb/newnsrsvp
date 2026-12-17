import 'package:flutter_test/flutter_test.dart';
import 'package:nsrsvp_mobile/policy.dart';
void main(){test('strict app origin and feature routes',(){expect(trusted(base.resolve('contacts')),isTrue);expect(trusted(Uri.parse('https://mysmartsolution.co.in.evil.test/webs/nsrsvp/contacts')),isFalse);expect(trusted(Uri.parse('http://mysmartsolution.co.in/webs/nsrsvp/contacts')),isFalse);expect(trusted(Uri.parse('https://mysmartsolution.co.in/other')),isFalse);expect(nativeAction(base.resolve('__native/contacts'),base.resolve('contacts')),'contacts');expect(nativeAction(base.resolve('__native/contacts'),base.resolve('login')),isNull);expect(nativeAction(base.resolve('__native/contacts'),base.resolve('rsvp-wizard')),'contacts');expect(nativeAction(base.resolve('__native/contacts'),base.resolve('rsvp-wizard-other')),isNull);expect(nativeAction(base.resolve('__native/contacts'),base.resolve('contacts/')),'contacts');expect(nativeAction(base.resolve('__native/contacts'),base.resolve('contacts?edit=123')),'contacts');expect(nativeAction(base.resolve('__native/push'),base.resolve('notifications')),'push');expect(nativeAction(base.resolve('__native/flow'),base.resolve('whatsapp/flows/58d1d61c-77c2-4488-9998-9f858e581480/design')),'flow');expect(nativeAction(base.resolve('__native/flow'),base.resolve('whatsapp/flows')),isNull);expect(nativeAction(base.resolve('__native/flow'),Uri.parse('https://evil.test/whatsapp/flows/58d1d61c-77c2-4488-9998-9f858e581480/design')),isNull);});
test('contact search and repeated numbers',(){
expect(distinctNumbers(['+91 98765 43210','+919876543210','022-123456','']),['+91 98765 43210','022-123456']);
expect(contactMatches('11111','A',['+91 98-765 43210'],const []),isFalse);
expect(contactMatches('9876543','A',['+91 98-765 43210'],const []),isTrue);
expect(contactMatches('ali','Ali Bhai',const [],const []),isTrue);
expect(contactMatches('zz','Ali',const [],['ali@example.com']),isFalse);
});test('contact pages',(){
expect(contactPage(base.resolve('contacts?group=1')),isTrue);
expect(contactPage(base.resolve('index.php/rsvp-wizard?type=wedding')),isTrue);
expect(contactPage(base.resolve('login')),isFalse);
expect(contactPage(Uri.parse('https://evil.test/webs/nsrsvp/contacts')),isFalse);
});test('phone book rows',(){
final e=PhoneEntry.fromMap({'id':7,'name':' ','phones':['+91 98765 43210','+919876543210'],'emails':null});
expect(e.id,'7');
expect(e.phones,['+91 98765 43210']);
expect(e.name,'+91 98765 43210');
expect(e.emails,isEmpty);
});}
