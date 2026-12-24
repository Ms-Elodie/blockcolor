"""Build a separate animated character model without changing the original mesh."""

import bpy
import gzip
import os
import shutil
import tempfile
from mathutils import Quaternion, Vector


MODEL_DIR = os.path.dirname(os.path.abspath(__file__))
SOURCE_GZ = os.path.join(MODEL_DIR, "character.blend.gz")
TEXTURE = os.path.join(MODEL_DIR, "character.png")
REFERENCE_MODEL = os.path.join(MODEL_DIR, "character.b3d")
OUTPUT_MODEL = os.path.join(MODEL_DIR, "character_animated.b3d")
FIRST_POSE_FRAME = 582
SAMPLES = (0, 6, 12, 18, 24)

pose_cycles = {
    "sit": (
        {"LeftUpLeg": ("Z", 1.05), "RightUpLeg": ("Z", 1.05),
         "LeftLeg": ("Z", -1.15), "RightLeg": ("Z", -1.15),
         "LeftFoot": ("Z", 0.25), "RightFoot": ("Z", 0.25),
         "LeftArm": ("X", 0.15), "RightArm": ("X", 0.15),
         "LeftForeArm": ("X", 0.45), "RightForeArm": ("X", 0.45)},
        {"LeftUpLeg": ("Z", 1.05), "RightUpLeg": ("Z", 1.05),
         "LeftLeg": ("Z", -1.15), "RightLeg": ("Z", -1.15),
         "LeftFoot": ("Z", 0.25), "RightFoot": ("Z", 0.25),
         "LeftArm": ("X", 0.15), "RightArm": ("X", 0.15),
         "LeftForeArm": ("X", 0.45), "RightForeArm": ("X", 0.45)},
        {"LeftUpLeg": ("Z", 1.05), "RightUpLeg": ("Z", 1.05),
         "LeftLeg": ("Z", -1.15), "RightLeg": ("Z", -1.15),
         "LeftFoot": ("Z", 0.25), "RightFoot": ("Z", 0.25),
         "LeftArm": ("X", 0.18), "RightArm": ("X", 0.18),
         "LeftForeArm": ("X", 0.5), "RightForeArm": ("X", 0.5)},
        {"LeftUpLeg": ("Z", 1.05), "RightUpLeg": ("Z", 1.05),
         "LeftLeg": ("Z", -1.15), "RightLeg": ("Z", -1.15),
         "LeftFoot": ("Z", 0.25), "RightFoot": ("Z", 0.25),
         "LeftArm": ("X", 0.15), "RightArm": ("X", 0.15),
         "LeftForeArm": ("X", 0.45), "RightForeArm": ("X", 0.45)},
        {"LeftUpLeg": ("Z", 1.05), "RightUpLeg": ("Z", 1.05),
         "LeftLeg": ("Z", -1.15), "RightLeg": ("Z", -1.15),
         "LeftFoot": ("Z", 0.25), "RightFoot": ("Z", 0.25),
         "LeftArm": ("X", 0.15), "RightArm": ("X", 0.15),
         "LeftForeArm": ("X", 0.45), "RightForeArm": ("X", 0.45)},
    ),
    "computer": (
        {"LeftArm": ("X", 0.7), "RightArm": ("X", 0.7),
         "LeftForeArm": ("X", 0.85), "RightForeArm": ("X", 1.0)},
        {"LeftArm": ("X", 0.7), "RightArm": ("X", 0.7),
         "LeftForeArm": ("X", 1.0), "RightForeArm": ("X", 0.85)},
        {"LeftArm": ("X", 0.7), "RightArm": ("X", 0.7),
         "LeftForeArm": ("X", 0.85), "RightForeArm": ("X", 1.0)},
        {"LeftArm": ("X", 0.7), "RightArm": ("X", 0.7),
         "LeftForeArm": ("X", 1.0), "RightForeArm": ("X", 0.85)},
        {"LeftArm": ("X", 0.7), "RightArm": ("X", 0.7),
         "LeftForeArm": ("X", 0.85), "RightForeArm": ("X", 1.0)},
    ),
    "cook": (
        {"LeftArm": ("X", 0.45), "RightArm": ("X", 0.7),
         "LeftForeArm": ("X", 0.75), "RightForeArm": ("X", 1.0),
         "RightHand": ("Y", -0.15)},
        {"LeftArm": ("X", 0.45), "RightArm": ("X", 0.7),
         "LeftForeArm": ("X", 0.75), "RightForeArm": ("X", 1.0),
         "RightHand": ("Y", 0.2)},
        {"LeftArm": ("X", 0.45), "RightArm": ("X", 0.7),
         "LeftForeArm": ("X", 0.75), "RightForeArm": ("X", 1.0),
         "RightHand": ("Y", -0.15)},
        {"LeftArm": ("X", 0.45), "RightArm": ("X", 0.7),
         "LeftForeArm": ("X", 0.75), "RightForeArm": ("X", 1.0),
         "RightHand": ("Y", 0.2)},
        {"LeftArm": ("X", 0.45), "RightArm": ("X", 0.7),
         "LeftForeArm": ("X", 0.75), "RightForeArm": ("X", 1.0),
         "RightHand": ("Y", -0.15)},
    ),
    "wash": (
        {"LeftArm": ("X", 0.65), "RightArm": ("X", 0.65),
         "LeftForeArm": ("X", 1.15), "RightForeArm": ("X", 1.15)},
        {"LeftArm": ("X", 0.65), "RightArm": ("X", 0.65),
         "LeftForeArm": ("X", 1.0), "RightForeArm": ("X", 1.3)},
        {"LeftArm": ("X", 0.65), "RightArm": ("X", 0.65),
         "LeftForeArm": ("X", 1.15), "RightForeArm": ("X", 1.15)},
        {"LeftArm": ("X", 0.65), "RightArm": ("X", 0.65),
         "LeftForeArm": ("X", 1.3), "RightForeArm": ("X", 1.0)},
        {"LeftArm": ("X", 0.65), "RightArm": ("X", 0.65),
         "LeftForeArm": ("X", 1.15), "RightForeArm": ("X", 1.15)},
    ),
    "eat": (
        {"LeftArm": ("X", 0.15), "RightArm": ("X", 0.85),
         "LeftForeArm": ("X", 0.35), "RightForeArm": ("X", 1.35)},
        {"LeftArm": ("X", 0.15), "RightArm": ("X", 0.95),
         "LeftForeArm": ("X", 0.35), "RightForeArm": ("X", 1.5)},
        {"LeftArm": ("X", 0.15), "RightArm": ("X", 0.85),
         "LeftForeArm": ("X", 0.35), "RightForeArm": ("X", 1.35)},
        {"LeftArm": ("X", 0.15), "RightArm": ("X", 0.95),
         "LeftForeArm": ("X", 0.35), "RightForeArm": ("X", 1.5)},
        {"LeftArm": ("X", 0.15), "RightArm": ("X", 0.85),
         "LeftForeArm": ("X", 0.35), "RightForeArm": ("X", 1.35)},
    ),
}


def clear_generated_frames(action):
    for curve in action.fcurves:
        for index in range(len(curve.keyframe_points) - 1, -1, -1):
            if curve.keyframe_points[index].co.x >= FIRST_POSE_FRAME:
                curve.keyframe_points.remove(curve.keyframe_points[index])
        curve.update()


def insert_pose(armature, action, scene, frame, base, deltas):
    armature.animation_data.action = action
    scene.frame_set(26)
    for pose_bone in armature.pose.bones:
        pose_bone.rotation_quaternion = base[pose_bone.name][0]
        pose_bone.location = base[pose_bone.name][1]
    for bone_name, (axis, angle) in deltas.items():
        pose_bone = armature.pose.bones[bone_name]
        axis_vector = {"X": Vector((1, 0, 0)), "Y": Vector((0, 1, 0)),
                       "Z": Vector((0, 0, 1))}[axis]
        pose_bone.rotation_quaternion = (
            base[bone_name][0] @ Quaternion(axis_vector, angle)
        )
    for pose_bone in armature.pose.bones:
        pose_bone.keyframe_insert(
            data_path="rotation_quaternion", frame=frame, group=pose_bone.name
        )
    armature.pose.bones["Hips"].keyframe_insert(
        data_path="location", frame=frame, group="Hips"
    )


def clear_scene_objects():
    if bpy.context.object and bpy.context.object.mode != "OBJECT":
        bpy.ops.object.mode_set(mode="OBJECT")
    for obj in list(bpy.context.scene.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for data in list(bpy.data.meshes):
        if data.users == 0:
            bpy.data.meshes.remove(data)
    for data in list(bpy.data.armatures):
        if data.users == 0:
            bpy.data.armatures.remove(data)


def read_model_signature(filepath):
    clear_scene_objects()
    result = bpy.ops.import_scene.b3d(
        filepath=filepath,
        constrain_size=0,
        use_apply_transform=False,
    )
    if "FINISHED" not in result:
        raise RuntimeError("Could not import B3D model for validation: " + filepath)

    mesh = next(
        (obj for obj in bpy.context.scene.objects
         if obj.type == "MESH" and obj.name == "Human_Mesh"),
        None,
    )
    armature = next(
        (obj for obj in bpy.context.scene.objects if obj.type == "ARMATURE"),
        None,
    )
    if not mesh or not armature:
        raise RuntimeError("B3D model is missing the character mesh or armature.")

    return {
        "dimensions": tuple(mesh.dimensions),
        "vertices": tuple(tuple(vertex.co) for vertex in mesh.data.vertices),
        "bones": {
            bone.name: (
                bone.parent.name if bone.parent else None,
                tuple(value for row in bone.matrix_local for value in row),
            )
            for bone in armature.data.bones
        },
    }


def read_b3d_data(filepath):
    try:
        from io_scene_b3d.B3DParser import B3DList
    except ImportError as error:
        raise RuntimeError(
            "The Blender B3D parser is required to validate the candidate."
        ) from error
    return B3DList().parse(filepath)


def validate_model_preservation(reference_path, candidate_path):
    try:
        bpy.ops.import_scene.b3d.get_rna_type()
    except KeyError as error:
        raise RuntimeError(
            "The Blender B3D importer is required to validate the candidate."
        ) from error

    reference = read_model_signature(reference_path)
    candidate = read_model_signature(candidate_path)
    reference_b3d = read_b3d_data(reference_path)
    candidate_b3d = read_b3d_data(candidate_path)

    if len(reference["vertices"]) != len(candidate["vertices"]):
        raise RuntimeError("Candidate B3D changed the character mesh vertex count.")
    if len(reference["bones"]) != len(candidate["bones"]):
        raise RuntimeError("Candidate B3D changed the character skeleton.")
    if set(reference["bones"]) != set(candidate["bones"]):
        raise RuntimeError("Candidate B3D changed the character bone names.")

    dimensions_delta = max(
        abs(left - right)
        for left, right in zip(reference["dimensions"], candidate["dimensions"])
    )
    if dimensions_delta > 0.001:
        raise RuntimeError("Candidate B3D changed the character proportions.")

    vertices_delta = max(
        (
            sum((left - right) ** 2 for left, right in zip(ref, new)) ** 0.5
            for ref, new in zip(reference["vertices"], candidate["vertices"])
        ),
        default=0,
    )
    if vertices_delta > 0.0001:
        raise RuntimeError("Candidate B3D changed the character mesh geometry.")

    for name, (parent, matrix) in reference["bones"].items():
        candidate_parent, candidate_matrix = candidate["bones"][name]
        if parent != candidate_parent:
            raise RuntimeError("Candidate B3D changed the bone hierarchy.")
        if max(abs(left - right) for left, right in zip(matrix, candidate_matrix)) > 0.01:
            raise RuntimeError("Candidate B3D changed a character bone transform.")

    def skin_weights(data):
        return {
            node["name"]: tuple(node.get("bones", ()))
            for node in data.get("nodes", ())
            if "bones" in node
        }

    if skin_weights(reference_b3d) != skin_weights(candidate_b3d):
        raise RuntimeError("Candidate B3D changed the character skin weights.")

    expected_end = FIRST_POSE_FRAME + len(pose_cycles) * 25 - 1
    if candidate_b3d.get("frames") != expected_end:
        raise RuntimeError("Candidate B3D is missing the complete activity frame range.")

    animation_nodes = {
        node["name"]: {
            key["frame"]: key.get("rotation", ())
            for key in node.get("keys", ())
        }
        for node in candidate_b3d.get("nodes", ())
    }
    active_bones = {
        "sit": ("LeftArm", "LeftForeArm"),
        "computer": ("LeftForeArm", "RightForeArm"),
        "cook": ("RightForeArm", "RightHand"),
        "wash": ("LeftForeArm", "RightForeArm"),
        "eat": ("RightArm", "RightForeArm"),
    }
    for index, name in enumerate(pose_cycles):
        clip_start = FIRST_POSE_FRAME + index * 25
        sample_frames = [clip_start + offset + 1 for offset in SAMPLES]
        clip_moves = False
        for bone in active_bones[name]:
            if bone not in animation_nodes or any(
                frame not in animation_nodes[bone] for frame in sample_frames
            ):
                raise RuntimeError(
                    "Candidate B3D is missing animation keys for " + bone
                )
            samples = [animation_nodes[bone][frame] for frame in sample_frames]
            if any(
                max(
                    (abs(left - right) for left, right in zip(first, second)),
                    default=0,
                ) > 0.01
                for first, second in zip(samples, samples[1:])
            ):
                clip_moves = True
                break
        if not clip_moves:
            raise RuntimeError("Candidate B3D activity clip has no motion: " + name)


def main():
    if not os.path.isfile(SOURCE_GZ):
        raise FileNotFoundError(SOURCE_GZ)
    if not os.path.isfile(REFERENCE_MODEL):
        raise FileNotFoundError(REFERENCE_MODEL)
    temp_dir = tempfile.mkdtemp(prefix="blockcolor-character-build-")
    source_blend = os.path.join(temp_dir, "character.blend")
    with gzip.open(SOURCE_GZ, "rb") as source, open(source_blend, "wb") as target:
        shutil.copyfileobj(source, target)
    bpy.ops.wm.open_mainfile(filepath=source_blend)

    armature = bpy.data.objects.get("Human Armature")
    mesh = bpy.data.objects.get("Human_Mesh")
    if not armature or not mesh or not armature.animation_data:
        raise RuntimeError("The archived BlockColor character rig is incomplete.")
    if "ArmatureAction" not in bpy.data.actions:
        raise RuntimeError("The expected original character actions are missing.")

    try:
        bpy.ops.export_scene.b3d.get_rna_type()
    except KeyError as error:
        raise RuntimeError(
            "Install the Blender 4-compatible io_scene_b3d exporter before building."
        ) from error

    armature_modifier = next(
        (modifier for modifier in mesh.modifiers if modifier.type == "ARMATURE"),
        None,
    )
    if armature_modifier is None:
        armature_modifier = mesh.modifiers.new("BlockColor Armature", "ARMATURE")
    armature_modifier.object = armature

    scene = bpy.context.scene
    main_action = bpy.data.actions["ArmatureAction"]
    clear_generated_frames(main_action)
    armature.animation_data.action = main_action
    scene.frame_set(26)
    base = {
        pose_bone.name: (
            pose_bone.rotation_quaternion.copy(),
            pose_bone.location.copy(),
        )
        for pose_bone in armature.pose.bones
    }

    for index, (name, cycle) in enumerate(pose_cycles.items()):
        clip_start = FIRST_POSE_FRAME + index * 25
        for sample_index, deltas in enumerate(cycle):
            insert_pose(
                armature, main_action, scene,
                clip_start + SAMPLES[sample_index], base, deltas,
            )

    armature.animation_data.action = main_action
    scene.frame_start = 0
    scene.frame_end = FIRST_POSE_FRAME + len(pose_cycles) * 25 - 1
    scene.frame_set(26)

    image = bpy.data.images.load(TEXTURE, check_existing=True)
    image.pack()
    for material in bpy.data.materials:
        if material.use_nodes:
            for node in material.node_tree.nodes:
                if node.type == "TEX_IMAGE":
                    node.image = image

    b3d_temp = os.path.join(temp_dir, "character.b3d")
    result = bpy.ops.export_scene.b3d(
        filepath=b3d_temp,
        use_selection=False,
        use_visible=False,
        object_mesh=True,
        object_armature=True,
        object_camera=False,
        object_light=False,
    )
    if "FINISHED" not in result or not os.path.isfile(b3d_temp):
        raise RuntimeError("Blender did not produce the character B3D export.")

    validate_model_preservation(REFERENCE_MODEL, b3d_temp)
    os.replace(b3d_temp, OUTPUT_MODEL)
    shutil.rmtree(temp_dir)
    print("Built character_animated.b3d; original character.b3d was not changed.")


main()
