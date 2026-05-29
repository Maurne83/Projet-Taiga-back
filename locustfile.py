from locust import HttpUser, task, between
import json

# Credentials du superuser créé sur staging
TAIGA_USERNAME = "admin"
TAIGA_PASSWORD = "123456"


class TaigaUser(HttpUser):
    wait_time = between(1, 3)
    token = None
    project_id = None

    def on_start(self):
        # Authentification
        response = self.client.post(
            "/api/v1/auth",
            json={
                "type": "normal",
                "username": TAIGA_USERNAME,
                "password": TAIGA_PASSWORD,
            },
            name="POST /api/v1/auth",
        )
        if response.status_code == 200:
            data = response.json()
            self.token = data.get("auth_token")
            self.client.headers.update({"Authorization": f"Bearer {self.token}"})
        else:
            self.token = None

    @task(3)
    def get_projects(self):
        # Liste des projets
        self.client.get("/api/v1/projects", name="GET /api/v1/projects")

    @task(2)
    def get_project_detail(self):
        if not self.project_id:
            # Récupère le premier projet disponible
            response = self.client.get(
                "/api/v1/projects?member=1&order_by=memberships__user_order&slight=true",
                name="GET /api/v1/projects (slight)",
            )
            if response.status_code == 200:
                projects = response.json()
                if projects:
                    self.project_id = projects[0]["id"]
        else:
            self.client.get(
                f"/api/v1/projects/{self.project_id}",
                name="GET /api/v1/projects/:id",
            )

    @task(2)
    def get_userstories(self):
        if self.project_id:
            self.client.get(
                f"/api/v1/userstories?project={self.project_id}",
                name="GET /api/v1/userstories",
            )

    @task(1)
    def get_milestones(self):
        if self.project_id:
            self.client.get(
                f"/api/v1/milestones?project={self.project_id}",
                name="GET /api/v1/milestones",
            )

    @task(1)
    def get_issues(self):
        if self.project_id:
            self.client.get(
                f"/api/v1/issues?project={self.project_id}",
                name="GET /api/v1/issues",
            )

    @task(1)
    def get_members(self):
        if self.project_id:
            self.client.get(
                f"/api/v1/memberships?project={self.project_id}",
                name="GET /api/v1/memberships",
            )