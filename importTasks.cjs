const admin = require('firebase-admin');
const tasks = require('./tasks-import.json').__collection__.tasks;
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

async function importTasks() {
  for (const key in tasks) {
    const task = tasks[key];
    await db.collection('tasks').doc(task.id).set(task);
    console.log(`Task ${task.id} imported`);
  }
  console.log('All tasks imported!');
}

importTasks().catch(console.error);
