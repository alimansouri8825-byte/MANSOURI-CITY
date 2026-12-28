using UnityEngine;

public class FollowCamera : MonoBehaviour
{
    public Transform target;
    Transform playerTarget;
    public float distance = 6f;
    public float height = 2.2f;
    public float sensitivity = 2.2f;
    float yaw;
    float pitch = 13f;
    void Start() { playerTarget = target; }
    void LateUpdate()
    {
        if (SimpleCarController.ActiveCar != null) target = SimpleCarController.ActiveCar.transform;
        else target = playerTarget;
        if (!target) return;
        if (Input.GetKeyDown(KeyCode.Escape)) Cursor.lockState = CursorLockMode.None;
        if (Input.GetMouseButtonDown(0)) Cursor.lockState = CursorLockMode.Locked;
        if (Cursor.lockState == CursorLockMode.Locked)
        {
            yaw += Input.GetAxis("Mouse X") * sensitivity * 3f;
            pitch -= Input.GetAxis("Mouse Y") * sensitivity * 2f;
            pitch = Mathf.Clamp(pitch, -8f, 48f);
        }
        Quaternion rotation = Quaternion.Euler(pitch, yaw, 0);
        Vector3 focus = target.position + Vector3.up * height;
        Vector3 desired = focus - rotation * Vector3.forward * distance;
        transform.position = Vector3.Lerp(transform.position, desired, 12f * Time.deltaTime);
        transform.rotation = Quaternion.LookRotation(focus - transform.position);
    }
}
