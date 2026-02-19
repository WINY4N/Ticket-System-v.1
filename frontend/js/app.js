const API_BASE_URL = 'http://localhost:5000/api';

const form = document.getElementById('ticketForm');
const successMessage = document.getElementById('successMessage');
const errorMessage = document.getElementById('errorMessage');
const errorText = document.getElementById('errorText');

form.addEventListener('submit', async (e) => {
  e.preventDefault();

  const formData = {
    subject: document.getElementById('subject').value.trim(),
    detail: document.getElementById('detail').value.trim(),
    customerName: document.getElementById('customerName').value.trim(),
    email: document.getElementById('email').value.trim(),
    phone: document.getElementById('phone').value.trim(),
    companyName: document.getElementById('companyName').value.trim(),
    priority: document.getElementById('priority').value,
  };

  // Validate email format
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!emailRegex.test(formData.email)) {
    showError('กรุณากรอกอีเมลให้ถูกต้อง');
    return;
  }

  try {
    const response = await fetch(`${API_BASE_URL}/tickets/create`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(formData),
    });

    const data = await response.json();

    if (!response.ok) {
      throw new Error(data.message || 'เกิดข้อผิดพลาด');
    }

    showSuccess(data.ticket.ticket_id);
  } catch (error) {
    console.error('Error:', error);
    showError(error.message);
  }
});

function showSuccess(ticketId) {
  form.style.display = 'none';
  errorMessage.style.display = 'none';

  document.getElementById('ticketId').textContent = ticketId;
  successMessage.style.display = 'block';

  // Scroll to success message
  successMessage.scrollIntoView({ behavior: 'smooth', block: 'center' });
}

function showError(message) {
  errorMessage.style.display = 'block';
  errorText.textContent = message || 'เกิดข้อผิดพลาดในการส่งรายงาน';

  // Hide success message
  successMessage.style.display = 'none';

  // Scroll to error message
  errorMessage.scrollIntoView({ behavior: 'smooth', block: 'center' });
}
