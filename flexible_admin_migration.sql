-- Maintenance 360 flexible machine configuration and technician reading records
ALTER TABLE public.dmms_records DROP CONSTRAINT IF EXISTS dmms_records_record_type_check;
ALTER TABLE public.dmms_records ADD CONSTRAINT dmms_records_record_type_check
CHECK (record_type IN (
 'machines','breakdowns','pms','downtimes','energy','workorders','panelmaster',
 'panelgroups','fieldsettings','formtemplates','pmtemplates','assignments',
 'auditlog','customreadings'
));
DROP POLICY IF EXISTS "technician insert own custom readings" ON public.dmms_records;
CREATE POLICY "technician insert own custom readings"
ON public.dmms_records FOR INSERT TO authenticated
WITH CHECK (
 public.dmms_current_role()='Technician'
 AND record_type='customreadings'
 AND created_by=auth.uid()
);
DROP POLICY IF EXISTS "technician update own custom readings" ON public.dmms_records;
CREATE POLICY "technician update own custom readings"
ON public.dmms_records FOR UPDATE TO authenticated
USING (
 public.dmms_current_role()='Technician'
 AND record_type='customreadings'
 AND created_by=auth.uid()
)
WITH CHECK (
 public.dmms_current_role()='Technician'
 AND record_type='customreadings'
 AND created_by=auth.uid()
);
DROP POLICY IF EXISTS "technician update assigned work" ON public.dmms_records;
CREATE POLICY "technician update assigned work"
ON public.dmms_records FOR UPDATE TO authenticated
USING (
 public.dmms_current_role()='Technician'
 AND record_type='assignments'
 AND payload->>'assignedTo' = (
   SELECT user_id_text FROM public.dmms_profiles WHERE user_id=auth.uid() AND active=true
 )
)
WITH CHECK (
 public.dmms_current_role()='Technician'
 AND record_type='assignments'
 AND payload->>'assignedTo' = (
   SELECT user_id_text FROM public.dmms_profiles WHERE user_id=auth.uid() AND active=true
 )
);
