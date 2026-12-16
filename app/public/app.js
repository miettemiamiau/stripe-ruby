let csrfToken = "";

async function initializeCsrfToken() {
  const response = await fetch("/api/csrf");
  if (!response.ok) {
    throw new Error("Could not initialize the secure form");
  }
  const body = await response.json();
  csrfToken = body.token;
}

document.getElementById("account-form").addEventListener("submit", async (event) => {
  event.preventDefault();

  const form = new FormData(event.currentTarget);
  const status = document.getElementById("status");
  status.textContent = "Creating account...";

  try {
    const response = await fetch("/api/accounts", {
      method: "POST",
      credentials: "same-origin",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": csrfToken,
      },
      body: JSON.stringify({
        display_name: form.get("display_name"),
        contact_email: form.get("contact_email"),
        contact_phone: form.get("contact_phone"),
      }),
    });
    const body = await response.json();
    if (!response.ok) {
      throw new Error(body.error || "Account creation failed");
    }
    status.textContent = `Created account ${body.account_id}. Token status recorded on the local chain in transaction ${body.blockchain_transaction_hash}.`;
  } catch (error) {
    status.textContent = error.message;
  }
});

initializeCsrfToken().catch((error) => {
  document.getElementById("status").textContent = error.message;
});
