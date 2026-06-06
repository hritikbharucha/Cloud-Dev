const apiBase = "http://localhost:8000";
const jobsBody = document.querySelector("#jobs");
const refreshButton = document.querySelector("#refresh");
const form = document.querySelector("#job-form");

async function loadJobs() {
  const response = await fetch(`${apiBase}/jobs`);
  const jobs = await response.json();
  jobsBody.innerHTML = jobs.map((job) => `
    <tr>
      <td>${job.id}</td>
      <td>${job.filename}</td>
      <td>${job.operation}</td>
      <td>${job.status}</td>
      <td>${job.result ?? ""}</td>
    </tr>
  `).join("");
}

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  const payload = {
    filename: document.querySelector("#filename").value,
    operation: document.querySelector("#operation").value
  };
  await fetch(`${apiBase}/jobs`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload)
  });
  form.reset();
  await loadJobs();
});

refreshButton.addEventListener("click", loadJobs);
loadJobs().catch(console.error);

