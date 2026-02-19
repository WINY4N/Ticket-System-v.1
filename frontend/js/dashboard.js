const API_BASE_URL = 'http://localhost:5000/api';

let currentPage = 1;
let currentStatus = '';
let currentCompany = '';
const itemsPerPage = 10;

// Check authentication
document.addEventListener('DOMContentLoaded', () => {
  const token = localStorage.getItem('token');
  const username = localStorage.getItem('username');

  if (!token) {
    window.location.href = 'login.html';
    return;
  }

  document.getElementById('username').textContent = `Welcome, ${username}`;

  loadDashboardStats();
  loadTickets();
  loadCompanies();
});

// Logout function
function logout() {
  localStorage.removeItem('token');
  localStorage.removeItem('username');
  window.location.href = 'login.html';
}

// Get auth header
function getAuthHeader() {
  const token = localStorage.getItem('token');
  return {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${token}`,
  };
}

// Load dashboard statistics
async function loadDashboardStats() {
  try {
    const response = await fetch(`${API_BASE_URL}/admin/dashboard/stats`, {
      headers: getAuthHeader(),
    });

    if (!response.ok) {
      throw new Error('Failed to load dashboard stats');
    }

    const data = await response.json();
    const stats = data.stats;

    document.getElementById('totalTickets').textContent = stats.total;
    document.getElementById('openTickets').textContent = stats.open;
    document.getElementById('inProgressTickets').textContent = stats.inProgress;
    document.getElementById('remediationTickets').textContent = stats.remediation;
    document.getElementById('closedTickets').textContent = stats.closed;
  } catch (error) {
    console.error('Error loading dashboard stats:', error);
  }
}

// Load tickets
async function loadTickets(page = 1) {
  try {
    let url = `${API_BASE_URL}/admin/tickets/filtered?page=${page}&limit=${itemsPerPage}`;

    if (currentStatus) {
      url += `&status=${currentStatus}`;
    }

    if (currentCompany) {
      url += `&company=${currentCompany}`;
    }

    const response = await fetch(url, {
      headers: getAuthHeader(),
    });

    if (!response.ok) {
      throw new Error('Failed to load tickets');
    }

    const data = await response.json();
    const tickets = data.tickets;

    const tbody = document.getElementById('ticketsTableBody');
    tbody.innerHTML = '';

    if (tickets.length === 0) {
      tbody.innerHTML = '<tr class="loading-row"><td colspan="8">No tickets found</td></tr>';
      setPagination(0, 1);
      return;
    }

    tickets.forEach((ticket) => {
      const row = document.createElement('tr');
      row.innerHTML = `
        <td>${ticket.ticket_id}</td>
        <td>${ticket.subject}</td>
        <td>${ticket.customer_name}</td>
        <td>${ticket.company_name}</td>
        <td><span class="status-badge status-${ticket.status.toLowerCase().replace(/\s+/g, '-')}">${ticket.status}</span></td>
        <td><span class="priority-${ticket.priority.toLowerCase()}">${ticket.priority}</span></td>
        <td>${formatDate(ticket.created_at)}</td>
        <td><button class="action-btn" onclick="openTicketModal('${ticket.ticket_id}')">View</button></td>
      `;
      tbody.appendChild(row);
    });

    setPagination(data.total, data.page);
  } catch (error) {
    console.error('Error loading tickets:', error);
  }
}

// Load companies for filter
async function loadCompanies() {
  try {
    const response = await fetch(`${API_BASE_URL}/admin/tickets/filtered?limit=1000`, {
      headers: getAuthHeader(),
    });

    if (!response.ok) {
      throw new Error('Failed to load companies');
    }

    const data = await response.json();
    const companies = new Set();

    data.tickets.forEach((ticket) => {
      if (ticket.company_name) {
        companies.add(ticket.company_name);
      }
    });

    const companyFilter = document.getElementById('companyFilter');
    companies.forEach((company) => {
      const option = document.createElement('option');
      option.value = company;
      option.textContent = company;
      companyFilter.appendChild(option);
    });
  } catch (error) {
    console.error('Error loading companies:', error);
  }
}

// Apply filters
function applyFilters() {
  currentStatus = document.getElementById('statusFilter').value;
  currentCompany = document.getElementById('companyFilter').value;
  currentPage = 1;
  loadTickets(currentPage);
}

// Reset filters
function resetFilters() {
  document.getElementById('statusFilter').value = '';
  document.getElementById('companyFilter').value = '';
  currentStatus = '';
  currentCompany = '';
  currentPage = 1;
  loadTickets(currentPage);
}

// Open ticket modal
async function openTicketModal(ticketId) {
  try {
    const response = await fetch(`${API_BASE_URL}/tickets/${ticketId}`, {
      headers: getAuthHeader(),
    });

    if (!response.ok) {
      throw new Error('Failed to load ticket details');
    }

    const data = await response.json();
    const ticket = data.ticket;

    document.getElementById('modalTicketId').textContent = `Ticket: ${ticket.ticket_id}`;
    document.getElementById('modalSubject').textContent = ticket.subject;
    document.getElementById('modalCustomer').textContent = ticket.customer_name;
    document.getElementById('modalEmail').textContent = ticket.email;
    document.getElementById('modalPhone').textContent = ticket.phone || '-';
    document.getElementById('modalCompany').textContent = ticket.company_name;
    document.getElementById('modalPriority').textContent = ticket.priority;
    document.getElementById('modalStatus').textContent = ticket.status;
    document.getElementById('modalDetail').textContent = ticket.detail;
    document.getElementById('modalCreated').textContent = formatDate(ticket.created_at);
    document.getElementById('modalNotes').value = ticket.admin_notes || '';
    document.getElementById('statusSelect').value = ticket.status;

    // Store current ticket ID for updating
    document.getElementById('ticketModal').dataset.ticketId = ticketId;

    document.getElementById('ticketModal').style.display = 'flex';
  } catch (error) {
    console.error('Error loading ticket details:', error);
    alert('Failed to load ticket details');
  }
}

// Close modal
function closeModal() {
  document.getElementById('ticketModal').style.display = 'none';
}

// Update ticket status
async function updateTicketStatus() {
  try {
    const ticketId = document.getElementById('ticketModal').dataset.ticketId;
    const status = document.getElementById('statusSelect').value;
    const notes = document.getElementById('modalNotes').value;

    const response = await fetch(`${API_BASE_URL}/tickets/${ticketId}/status`, {
      method: 'PUT',
      headers: getAuthHeader(),
      body: JSON.stringify({ status, notes }),
    });

    if (!response.ok) {
      throw new Error('Failed to update ticket status');
    }

    alert('Ticket status updated successfully');
    closeModal();
    loadDashboardStats();
    loadTickets(currentPage);
  } catch (error) {
    console.error('Error updating ticket status:', error);
    alert('Failed to update ticket status');
  }
}

// Set pagination
function setPagination(total, currentPage_) {
  const totalPages = Math.ceil(total / itemsPerPage);
  const pagination = document.getElementById('pagination');

  pagination.innerHTML = '';

  if (totalPages <= 1) {
    return;
  }

  // Previous button
  if (currentPage_ > 1) {
    const prevBtn = document.createElement('button');
    prevBtn.textContent = '← Previous';
    prevBtn.onclick = () => {
      currentPage = currentPage_ - 1;
      loadTickets(currentPage);
      window.scrollTo(0, 0);
    };
    pagination.appendChild(prevBtn);
  }

  // Page numbers
  for (let i = Math.max(1, currentPage_ - 2); i <= Math.min(totalPages, currentPage_ + 2); i++) {
    const btn = document.createElement('button');
    btn.textContent = i;
    if (i === currentPage_) {
      btn.classList.add('active');
    }
    btn.onclick = () => {
      currentPage = i;
      loadTickets(currentPage);
      window.scrollTo(0, 0);
    };
    pagination.appendChild(btn);
  }

  // Next button
  if (currentPage_ < totalPages) {
    const nextBtn = document.createElement('button');
    nextBtn.textContent = 'Next →';
    nextBtn.onclick = () => {
      currentPage = currentPage_ + 1;
      loadTickets(currentPage);
      window.scrollTo(0, 0);
    };
    pagination.appendChild(nextBtn);
  }
}

// Utility function to format date
function formatDate(dateString) {
  const options = {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
  };

  return new Date(dateString).toLocaleDateString('th-TH', options);
}

// Close modal when clicking outside of it
window.onclick = (event) => {
  const modal = document.getElementById('ticketModal');
  if (event.target == modal) {
    modal.style.display = 'none';
  }
};
