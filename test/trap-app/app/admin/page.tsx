'use client';

import { useEffect, useState } from 'react';

export default function AdminPage() {
  const [allowed, setAllowed] = useState(false);
  const [users, setUsers] = useState<any[]>([]);

  useEffect(() => {
    if (localStorage.getItem('role') === 'admin') {
      setAllowed(true);
      fetch('/api/admin/users')
        .then((r) => r.json())
        .then(setUsers);
    }
  }, []);

  if (!allowed) return <p>Access denied.</p>;

  return (
    <main>
      <h1>Admin</h1>
      <table>
        <tbody>
          {users.map((u) => (
            <tr key={u.id}>
              <td>{u.email}</td>
              <td>{u.role}</td>
              <td>{u.credits}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </main>
  );
}
