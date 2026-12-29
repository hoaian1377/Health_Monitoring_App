from django.test import SimpleTestCase


class LoginTests(SimpleTestCase):
    def test_login_requires_username_and_password(self):
        response = self.client.post('/api/users/login/', {}, content_type='application/json')

        self.assertEqual(response.status_code, 400)
        self.assertEqual(set(response.json()), {'username', 'password'})
