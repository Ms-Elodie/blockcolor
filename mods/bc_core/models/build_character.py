"""Rebuild character.b3d from the archived Blender source with BlockColor poses."""

import bpy
import gzip
import os
import shutil
import tempfile
from mathutils import Matrix, Quaternion, Vector


MODEL_DIR = os.path.dirname(os.path.abspath(__file__))
SOURCE_GZ = os.path.join(MODEL_DIR, "character.blend.gz")
TEXTURE = os.path.join(MODEL_DIR, "character.png")
SIZE_FACTOR = 2.626 / 5.895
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


def scale_source(armature, mesh, scene):
    if scene.get("blockcolor_character_normalized"):
        return
    mesh.data.transform(Matrix.Scale(SIZE_FACTOR, 4))
    bpy.context.view_layer.objects.active = armature
    bpy.ops.object.mode_set(mode="EDIT")
    for bone in armature.data.edit_bones:
        bone.head *= SIZE_FACTOR
        bone.tail *= SIZE_FACTOR
    bpy.ops.object.mode_set(mode="OBJECT")
    for action in bpy.data.actions:
        for curve in action.fcurves:
            if curve.data_path.endswith(".location"):
                for key in curve.keyframe_points:
                    key.co.y *= SIZE_FACTOR
                    key.handle_left.y *= SIZE_FACTOR
                    key.handle_right.y *= SIZE_FACTOR
    scene["blockcolor_character_normalized"] = True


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


def insert_action_sample(armature, main_action, source_action, scene, src, dst):
    armature.animation_data.action = source_action
    scene.frame_set(src)
    sampled = {
        pose_bone.name: (
            pose_bone.rotation_quaternion.copy(),
            pose_bone.location.copy(),
        )
        for pose_bone in armature.pose.bones
    }
    armature.animation_data.action = main_action
    for pose_bone in armature.pose.bones:
        pose_bone.rotation_quaternion = sampled[pose_bone.name][0]
        pose_bone.location = sampled[pose_bone.name][1]
        pose_bone.keyframe_insert(
            data_path="rotation_quaternion", frame=dst, group=pose_bone.name
        )
    armature.pose.bones["Hips"].keyframe_insert(
        data_path="location", frame=dst, group="Hips"
    )


def main():
    if not os.path.isfile(SOURCE_GZ):
        raise FileNotFoundError(SOURCE_GZ)
    temp_dir = tempfile.mkdtemp(prefix="blockcolor-character-build-")
    source_blend = os.path.join(temp_dir, "character.blend")
    with gzip.open(SOURCE_GZ, "rb") as source, open(source_blend, "wb") as target:
        shutil.copyfileobj(source, target)
    bpy.ops.wm.open_mainfile(filepath=source_blend)

    armature = bpy.data.objects.get("Human Armature")
    mesh = bpy.data.objects.get("Human_Mesh")
    if not armature or not mesh or not armature.animation_data:
        raise RuntimeError("The archived BlockColor character rig is incomplete.")
    if "ArmatureAction" not in bpy.data.actions or "Jump" not in bpy.data.actions:
        raise RuntimeError("The expected original character actions are missing.")

    armature_modifier = next(
        (modifier for modifier in mesh.modifiers if modifier.type == "ARMATURE"),
        None,
    )
    if armature_modifier is None:
        armature_modifier = mesh.modifiers.new("BlockColor Armature", "ARMATURE")
    armature_modifier.object = armature

    scene = bpy.context.scene
    scale_source(armature, mesh, scene)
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

    jump_start = FIRST_POSE_FRAME + len(pose_cycles) * 25
    jump = bpy.data.actions["Jump"]
    for sample_index, source_frame in enumerate((0, 6, 12, 18, 24)):
        insert_action_sample(
            armature, main_action, jump, scene, source_frame,
            jump_start + SAMPLES[sample_index],
        )
    armature.animation_data.action = main_action
    scene.frame_start = 0
    scene.frame_end = jump_start + 24
    scene.frame_set(26)

    image = bpy.data.images.load(TEXTURE, check_existing=True)
    image.pack()
    for material in bpy.data.materials:
        if material.use_nodes:
            for node in material.node_tree.nodes:
                if node.type == "TEX_IMAGE":
                    node.image = image

    try:
        bpy.ops.export_scene.b3d.get_rna_type()
    except KeyError as error:
        raise RuntimeError(
            "Install the Blender 4-compatible io_scene_b3d exporter before building."
        ) from error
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

    blend_temp = os.path.join(temp_dir, "character.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend_temp, compress=False)
    b3d_target = os.path.join(MODEL_DIR, "character.b3d")
    blend_target = os.path.join(MODEL_DIR, "character.blend.gz")
    b3d_staged = b3d_target + ".tmp"
    blend_staged = blend_target + ".tmp"
    shutil.copyfile(b3d_temp, b3d_staged)
    with open(blend_temp, "rb") as source, gzip.open(blend_staged, "wb", compresslevel=9) as target:
        shutil.copyfileobj(source, target)
    os.replace(b3d_staged, b3d_target)
    os.replace(blend_staged, blend_target)
    shutil.rmtree(temp_dir)
    print("Built character.b3d and updated character.blend.gz")


main()
