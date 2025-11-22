// Jason

const canvas = document.getElementById('canvas');

let lastUnlocked = new Date(0);
const CHROME_POINTERLOCK_WAIT = 1250; // 1.25s Based on testing...

// Function to request pointer lock
async function requestPointerLock() {
  if (document.pointerLockElement === canvas) {
    return; // Do nothing if already locked or a lock is pending
  }

  // Pointer Lock delay
  // https://discourse.threejs.org/t/how-to-avoid-pointerlockcontrols-error/33017/4
  const now = new Date();
  const ms = CHROME_POINTERLOCK_WAIT - (now.getTime() - lastUnlocked.getTime());
  if (ms > 0) {
    console.warn(
      'Pointerlock was just released, must wait one second before reactivating'
    );
    setTimeout(requestPointerLock, ms);
    return;
  }

  lastUnlocked = now;
  try {
    await canvas.requestPointerLock();
  } catch (err) {
    if (
      err instanceof Error &&
      err.name === 'SecurityError' &&
      err.message ===
      'The user has exited the lock before this request was completed.'
    ) {
      console.log(
        'Wait at least 1 second before trying to capture pointer after disabling'
      );
    }
  }
}

// Function to request fullscreen and pointer lock
async function enableFullscreenAndPointerLock() {
  if (canvas.requestFullscreen) {
    try {
      await canvas.requestFullscreen();
      await requestPointerLock();
    } catch (err) {
      console.error('Failed to enable fullscreen:', err);
    }
  } else {
    console.error('Fullscreen API is not supported by this browser.');
  }
}

// Event listener for clicks anywhere in the window
window.addEventListener('click', () => {
  document.pointerLockElement !== canvas && requestPointerLock();
});
// Event listener for pointer lock state changes
window.addEventListener('pointerlockchange', (e) => {
  if (document.pointerLockElement === null) {
    lastUnlocked = new Date();
  }
});
// Event listener for pointer lock errors
window.addEventListener('pointerlockerror', (err) => {
  console.error(err);
});

document.addEventListener("contextmenu", function (event) {
  event.preventDefault();
});

// Event listener for the fullscreen button
const fullscreenButton = document.getElementById('fullscreen-button');
fullscreenButton.addEventListener('click', enableFullscreenAndPointerLock);
