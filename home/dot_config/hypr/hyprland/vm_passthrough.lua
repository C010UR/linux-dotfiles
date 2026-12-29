local VM_CLASSES = {
  qemu = true,
  QEMU = true,
}

local function is_vm(window)
  return window ~= nil and VM_CLASSES[window.class] == true
end

local function in_passthrough()
  return hl.get_current_submap() == "vm_passthrough"
end

hl.define_submap("vm_passthrough", function()
  hl.bind("catchall", hl.dsp.no_op(), { non_consuming = true })
  hl.bind("CTRL + SHIFT + Escape", hl.dsp.submap("reset"))
end)

hl.bind("CTRL + ALT + SHIFT + V", function()
  if in_passthrough() then
    hl.dispatch(hl.dsp.submap("reset"))
  else
    hl.dispatch(hl.dsp.submap("vm_passthrough"))
  end
end, { submap_universal = true, description = "VM keyboard passthrough" })

hl.on("window.active", function(window)
  if is_vm(window) then
    hl.dispatch(hl.dsp.submap("vm_passthrough"))
  elseif in_passthrough() then
    hl.dispatch(hl.dsp.submap("reset"))
  end
end)
