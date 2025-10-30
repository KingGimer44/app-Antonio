// Import the functions you need from the SDKs you need
import { initializeApp } from 'firebase/app';
import { getAuth } from 'firebase/auth';
import { getFirestore } from 'firebase/firestore';

// Your web app's Firebase configuration
const firebaseConfig = {
  apiKey: "AIzaSyB9o_9PEYkgHQAFXLXpFgZ6nzYfFXXlOhs",
  authDomain: "turnos-fd8a8.firebaseapp.com",
  databaseURL: "https://turnos-fd8a8-default-rtdb.firebaseio.com",
  projectId: "turnos-fd8a8",
  storageBucket: "turnos-fd8a8.firebasestorage.app",
  messagingSenderId: "254522526633",
  appId: "1:254522526633:android:bf66d681a60dbf028c52b8"
};

// Initialize Firebase
const app = initializeApp(firebaseConfig);

// Initialize Firebase Authentication and get a reference to the service
export const auth = getAuth(app);

// Initialize Cloud Firestore and get a reference to the service
export const db = getFirestore(app);

export default app;