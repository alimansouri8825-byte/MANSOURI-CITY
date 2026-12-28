using UnityEngine;

[RequireComponent(typeof(CharacterController))]
public class ThirdPersonController : MonoBehaviour
{
    public float walkSpeed = 4.2f;
    public float runSpeed = 6.2f;
    public float gravity = -22f;
    public float jumpHeight = 1.15f;
    public Transform view;
    CharacterController controller;
    Vector3 verticalVelocity;

    void Awake() { controller = GetComponent<CharacterController>(); }
    void Update()
    {
        if (SimpleCarController.ActiveCar != null) return;
        float x = Input.GetAxisRaw("Horizontal");
        float z = Input.GetAxisRaw("Vertical");
        Vector3 forward = view ? Vector3.ProjectOnPlane(view.forward, Vector3.up).normalized : transform.forward;
        Vector3 right = view ? Vector3.ProjectOnPlane(view.right, Vector3.up).normalized : transform.right;
        Vector3 move = Vector3.ClampMagnitude(forward * z + right * x, 1f);
        float speed = Input.GetKey(KeyCode.LeftShift) ? runSpeed : walkSpeed;
        if (move.sqrMagnitude > 0.01f)
        {
            transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(move), 12f * Time.deltaTime);
            controller.Move(move * speed * Time.deltaTime);
        }
        if (controller.isGrounded && verticalVelocity.y < 0) verticalVelocity.y = -2f;
        if (controller.isGrounded && Input.GetKeyDown(KeyCode.Space))
            verticalVelocity.y = Mathf.Sqrt(jumpHeight * -2f * gravity);
        verticalVelocity.y += gravity * Time.deltaTime;
        controller.Move(verticalVelocity * Time.deltaTime);

        if (Input.GetKeyDown(KeyCode.E)) TryEnterCar();
    }
    void TryEnterCar()
    {
        SimpleCarController nearest = FindObjectOfType<SimpleCarController>();
        if (!nearest) return;
        foreach (var car in FindObjectsOfType<SimpleCarController>())
            if (Vector3.Distance(transform.position, car.transform.position) < Vector3.Distance(transform.position, nearest.transform.position)) nearest = car;
        if (Vector3.Distance(transform.position, nearest.transform.position) < 3.2f)
        {
            nearest.Enter(this);
            controller.enabled = false;
            GetComponent<Renderer>().enabled = false;
        }
    }
    public void ExitCar(Vector3 position)
    {
        transform.position = position;
        GetComponent<Renderer>().enabled = true;
        controller.enabled = true;
        verticalVelocity = Vector3.zero;
    }
}
