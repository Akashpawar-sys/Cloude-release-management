import unittest
from app import app
class Tests(unittest.TestCase):
 def setUp(self): self.c=app.test_client()
 def test_home(self):
  r=self.c.get("/"); self.assertEqual(r.status_code,200); self.assertEqual(r.json["service"],"enterprise-release-demo")
 def test_health(self): self.assertEqual(self.c.get("/health").json["status"],"healthy")
 def test_ready(self): self.assertEqual(self.c.get("/ready").json["status"],"ready")
 def test_metrics(self): self.assertEqual(self.c.get("/metrics").status_code,200)
if __name__=="__main__": unittest.main()
